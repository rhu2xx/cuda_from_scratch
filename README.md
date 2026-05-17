## 项目结构（主要目录）

- `CMakeLists.txt` — 顶层 CMake 配置，开启 CUDA 支持并控制示例与测试的构建。
- `cmake/` — 工具与辅助宏（例如自动安装/测试 helpers）。
- `include/` — 头文件接口（公共 API）。
- `src/` — 源码实现（含 `.cpp` 与 `.cu` 文件）。
  - `src/matmul/` — 矩阵乘法的主实现（CUDA kernel + host wrapper）。
  - `src/common/` — 工具函数（计时、检查宏等）。
- `tests/` — Google Test 单元测试（示例：验证 CPU/GPU 结果一致性）。
- `examples/` — （可选）示例程序。
- `build/` — 构建输出（建议使用 out-of-source 构建）。

## 主要实现/示例说明

- `matmul` 示例：实现了一个简单的矩阵乘法，包含：
  - CPU 参考实现（在 host 上计算）
  - CUDA kernel（`src/matmul/matmul.cu`），使用 Thrust 将数据拷贝到设备并执行 kernel，再拷回结果。
  - 测试（`tests/test_matmul.cpp`）：初始化随机矩阵，在 CPU 上计算参考解，然后在 GPU 上运行并比较结果。

该示例关注点在于：如何组织 CMake 支持 CUDA、如何写一个简单 kernel、如何在 host/device 间传输数据，以及如何在测试中验证数值正确性。

## 快速开始（在本地构建与运行）

建议使用 out-of-source 构建：

```sh
# 在项目根目录运行：
mkdir -p build && cd build
cmake -DCMAKE_EXPORT_COMPILE_COMMANDS=ON ..
make -j$(nproc)
```

构建完成后，可运行测试（仓库已开启 Testing 支持）：

```sh
# 在 build 目录内运行：
ctest --output-on-failure -j$(nproc)
# 或直接运行生成的可执行测试（示例路径）：
# ./tests/my_project_test_test_matmul
```

## VS Code 配置建议（可放在 `.vscode/`）

下面给出最小配置片段，方便在 VS Code 中编辑、构建与调试：

1) `c_cpp_properties.json`（指向 `compile_commands.json` 以获得更好的 IntelliSense）：

```json
{
  "configurations": [
    {
      "name": "Linux",
      "includePath": ["${workspaceFolder}/**"],
      "compilerPath": "/usr/bin/g++",
      "cStandard": "c11",
      "cppStandard": "c++17",
      "intelliSenseMode": "linux-gcc-x64",
      "compileCommands": "${workspaceFolder}/compile_commands.json"
    }
  ],
  "version": 4
}
```

2) `tasks.json`（添加一个 `make` 任务；如果你已使用 `cmake -DCMAKE_EXPORT_COMPILE_COMMANDS=ON` 生成 `compile_commands.json`，则不需要 `bear`）：

```json
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "make",
      "type": "shell",
      "command": "make -j$(nproc)",
      "group": "build",
      "problemMatcher": ["$gcc"],
      "detail": "Run make in workspace root (use 'bear' only if you need to capture compile commands)."
    }
  ]
}
```

3) `launch.json`（调试配置，替换 `program` 为实际生成的可执行文件路径）：

```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Launch (gdb)",
      "type": "cppdbg",
      "request": "launch",
      "program": "${workspaceFolder}/build/bin/path/to/executable",
      "cwd": "${workspaceFolder}",
      "MIMode": "gdb",
      "miDebuggerPath": "/usr/bin/gdb",
      "preLaunchTask": "make"
    }
  ]
}
```

4) `settings.json`（将 `.cu` 关联为 CUDA 语言以获得更好高亮）：

```json
{
  "files.associations": {
    "*.cu": "cuda-cpp",
    "*.cuh": "cuda-cpp",
  }
}
```

## 常见问题与排查建议

- 找不到 `nvcc` 或 CUDA：确保已正确安装 CUDA 工具包，并且 `nvcc` 在 PATH 中（例如 `/usr/local/cuda/bin`）。
- 构建失败（链接错误）：检查是否正确安装并链接 CUDA runtime（CUDAToolkit），以及 `CMAKE_CUDA_ARCHITECTURES` 是否适配你的 GPU。
- 调试时行为异常：建议在 CMake 中使用 `-O0 -g` 配置构建以便更好地调试内核与 host 代码。
- 浮点误差与比较：GPU 与 CPU 的浮点计算细节可能导致微小差异，测试中应使用合适的容差（例如相对误差或绝对误差阈值）。

## 贡献与扩展建议

- 想要扩展：可在 `src/` 下加入更多算子（卷积、归约、激活等）并添加对应测试。
- 性能调优：尝试基于 Shared Memory、分块优化（tiling）、使用 cuBLAS/cuDNN 或改用 Tensor Core（需要适配数据类型及矩阵布局）。
- CI 集成：可以把 CMake + ctest 集成到 CI（GitHub Actions / GitLab CI），并在拥有 GPU 的 runner 上运行。

---

如果你希望我把 README 翻译成英文、补充更多示例（比如 cuBLAS 版本或更完整的性能基准）、或帮你在 CI 中配置 GPU 测试，我可以继续帮你实现这些内容。
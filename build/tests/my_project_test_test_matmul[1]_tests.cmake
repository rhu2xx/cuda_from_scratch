add_test( MatmulTest.MatmulOnDevice /home/huhu/my_inference_framework/cuda_learning/build/tests/my_project_test_test_matmul [==[--gtest_filter=MatmulTest.MatmulOnDevice]==] --gtest_also_run_disabled_tests)
set_tests_properties( MatmulTest.MatmulOnDevice PROPERTIES WORKING_DIRECTORY /home/huhu/my_inference_framework/cuda_learning/build/tests SKIP_REGULAR_EXPRESSION [==[\[  SKIPPED \]]==])
set( my_project_test_test_matmul_TESTS MatmulTest.MatmulOnDevice)

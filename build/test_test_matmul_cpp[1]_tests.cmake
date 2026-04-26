add_test( MatmulTest.MatmulOnHost /home/huhu/my_inference_framework/cuda_learning/build/test_test_matmul_cpp [==[--gtest_filter=MatmulTest.MatmulOnHost]==] --gtest_also_run_disabled_tests)
set_tests_properties( MatmulTest.MatmulOnHost PROPERTIES WORKING_DIRECTORY /home/huhu/my_inference_framework/cuda_learning/build SKIP_REGULAR_EXPRESSION [==[\[  SKIPPED \]]==])
set( test_test_matmul_cpp_TESTS MatmulTest.MatmulOnHost)

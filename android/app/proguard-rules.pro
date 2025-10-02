# TensorFlow Lite optimization rules
-keep class org.tensorflow.lite.** { *; }
-keep class org.tensorflow.lite.gpu.** { *; }
-keep class org.tensorflow.lite.nnapi.** { *; }

# Keep native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Keep model inference classes
-keep class * extends org.tensorflow.lite.Interpreter { *; }
-keep class * extends org.tensorflow.lite.Delegate { *; }

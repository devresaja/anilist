# google_mobile_ads pulls androidx.work:work-runtime:2.7.0 (Room 2.2.5).
# R8 full mode strips the generated WorkDatabase_Impl no-arg constructor, but
# WorkManagerInitializer instantiates that class via reflection during startup,
# crashing release builds before Flutter even runs. Keep the class and its
# constructor.
-keep class androidx.work.impl.WorkDatabase_Impl { <init>(); }

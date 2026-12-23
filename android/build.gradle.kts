allprojects {
    repositories {
        google()
        mavenCentral()
    }

    // Crashlytics 3.x cannot upload its mapping on Gradle 9 (removed
    // groovy.util.XmlSlurper) and the AGP 9.3 lint crashes during release
    // builds. CI uploads the Crashlytics symbols itself, so both tasks are
    // skipped in every module (the app and plugin subprojects alike).
    tasks.configureEach {
        if (name.startsWith("lintVital") || name.startsWith("uploadCrashlyticsMappingFile")) {
            enabled = false
        }
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

allprojects {
    repositories {
        google()
        mavenCentral()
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
// Android lint crashes on the code of the Firebase and WebView plugins under Java 17: it calls List.removeLast(), which came with Java 21. The app itself is still checked.
subprojects {
    if (name.startsWith("firebase_") || name.startsWith("webview_flutter")) {
        tasks.matching { it.name.startsWith("lintVitalAnalyze") }.configureEach { enabled = false }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

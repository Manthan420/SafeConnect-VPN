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

// wireguard_flutter 0.1.3 hardcodes compileSdk 31, which its own AndroidX deps reject.
project(":wireguard_flutter").afterEvaluate {
    extensions.configure<com.android.build.gradle.LibraryExtension> { compileSdk = 36 }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

allprojects {
    repositories {
        google {
            content {
                includeGroupAndSubgroups("androidx")
                includeGroupAndSubgroups("com.android")
                includeGroupAndSubgroups("com.google")
            }
        }
        mavenCentral()
    }

    tasks.withType<AbstractCopyTask>().configureEach {
        exclude("**/._*")
        exclude("**/._**")
    }

    tasks.configureEach {
        doFirst {
            try {
                val buildDir = project.layout.buildDirectory.asFile.get()
                if (buildDir.exists()) {
                    buildDir.walkBottomUp().forEach { file ->
                        if (file.name.startsWith("._")) {
                            file.delete()
                        }
                    }
                }
            } catch (e: Exception) {
                // Ignore if build directory provider is not yet available
            }
        }
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    if (project.name == "app") {
        val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
        project.layout.buildDirectory.value(newSubprojectBuildDir)
    } else {
        val tmpDir = System.getProperty("java.io.tmpdir")
        project.layout.buildDirectory.set(file("$tmpDir/vynody_build/${project.name}"))
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

subprojects {
    plugins.withId("com.android.application") {
        val android = project.extensions.findByName("android") as? com.android.build.gradle.BaseExtension
        android?.ndkVersion = "28.2.13676358"
    }
    plugins.withId("com.android.library") {
        val android = project.extensions.findByName("android") as? com.android.build.gradle.BaseExtension
        android?.ndkVersion = "28.2.13676358"
        if (project.name == "file_picker" && !project.plugins.hasPlugin("org.jetbrains.kotlin.android")) {
            project.plugins.apply("org.jetbrains.kotlin.android")
            project.extensions.findByType(org.jetbrains.kotlin.gradle.dsl.KotlinAndroidProjectExtension::class.java)
                ?.compilerOptions
                ?.jvmTarget
                ?.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
        }
        val androidComponents = project.extensions.findByType(com.android.build.api.variant.AndroidComponentsExtension::class.java)
        androidComponents?.finalizeDsl { extension ->
            if (extension is com.android.build.api.dsl.LibraryExtension) {
                if ((extension.compileSdk ?: 0) < 36) {
                    extension.compileSdk = 36
                }
                val requestedAbiFilters = (project.findProperty("abiFilters") as? String)
                    ?.split(",")
                    ?.map { it.trim() }
                    ?.filter { it.isNotEmpty() }
                    .orEmpty()
                if (requestedAbiFilters.isNotEmpty()) {
                    extension.defaultConfig.ndk.abiFilters.clear()
                    extension.defaultConfig.ndk.abiFilters.addAll(requestedAbiFilters)
                }
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

plugins { kotlin("multiplatform") version "2.0.0" }
repositories { mavenCentral() }
kotlin {
    listOf(iosArm64(), iosSimulatorArm64(), iosX64()).forEach {
        it.binaries.framework { baseName = "Shared"; isStatic = true }
    }
}

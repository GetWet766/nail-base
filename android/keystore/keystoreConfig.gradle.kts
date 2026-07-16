import java.io.FileInputStream
import java.util.Properties

val keystoreConfigMap = mutableMapOf<String, Any?>()
val releaseKeystorePropsFile = rootProject.file("keystore/keystore_release.properties")

if (releaseKeystorePropsFile.exists()) {
    println("Start extract release keystore config from keystore_release.properties")
    val keystoreProps = Properties().apply {
        load(FileInputStream(releaseKeystorePropsFile))
    }
    keystoreConfigMap["storePassword"] = keystoreProps["storePassword"]
    keystoreConfigMap["keyPassword"] = keystoreProps["keyPassword"]
    keystoreConfigMap["keyAlias"] = keystoreProps["keyAlias"]
    keystoreConfigMap["storeFile"] = keystoreProps["storeFile"]
} else {
    println("Start extract release keystore config from global vars")
    keystoreConfigMap["storePassword"] = System.getenv("STORE_PASSWORD")
    keystoreConfigMap["keyPassword"] = System.getenv("KEY_PASSWORD")
    keystoreConfigMap["keyAlias"] = System.getenv("KEY_ALIAS")
    keystoreConfigMap["storeFile"] = System.getenv("STORE_FILE")
}

// Записываем в extra, чтобы другие модули могли получить доступ
extra["keystoreConfig"] = keystoreConfigMap

println("Extracted keystore config: ${extra["keystoreConfig"]}")

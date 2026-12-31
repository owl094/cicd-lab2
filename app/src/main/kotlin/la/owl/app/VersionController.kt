package la.owl.app

import org.springframework.beans.factory.annotation.Value
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.RestController
import java.net.InetAddress
import java.time.LocalDateTime

@RestController
class VersionController {
    @Value($$"${app.version:v1}")
    lateinit var appVersion: String

    @Value($$"${app.color:blue}")
    lateinit var appColor: String

    @GetMapping("/api/version")
    fun version(): LinkedHashMap<String, Any> {
        var hostname = "unknown"
        try {
            hostname = InetAddress.getLocalHost().hostName
        } catch (e: Exception) {
            e.printStackTrace()
        }

        return LinkedHashMap<String, Any>()
            .apply {
                this["version"] = appVersion
                this["color"] = appColor
                this["message"] = "CI/CD Test"
                this["hostname"] = hostname
                this["timestamp"] = LocalDateTime.now().toString()
            }
    }
}
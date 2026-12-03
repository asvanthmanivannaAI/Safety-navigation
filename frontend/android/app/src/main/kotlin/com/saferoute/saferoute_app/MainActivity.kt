package com.saferoute.saferoute_app

import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val deviceActionsChannel = "com.saferoute.saferoute_app/device_actions"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, deviceActionsChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "shareText" -> {
                        val text = call.argument<String>("text")
                        val subject = call.argument<String>("subject") ?: "SafeRoute Emergency SOS"
                        if (text.isNullOrBlank()) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        try {
                            val sendIntent = Intent(Intent.ACTION_SEND).apply {
                                type = "text/plain"
                                putExtra(Intent.EXTRA_SUBJECT, subject)
                                putExtra(Intent.EXTRA_TEXT, text)
                            }
                            val chooserIntent = Intent.createChooser(sendIntent, "Share SOS Alert")
                            startActivity(chooserIntent)
                            result.success(true)
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }

                    "openSms" -> {
                        val recipients = call.argument<String>("recipients") ?: ""
                        val body = call.argument<String>("body") ?: ""
                        try {
                            val smsIntent = Intent(Intent.ACTION_SENDTO, Uri.parse("smsto:$recipients")).apply {
                                putExtra("sms_body", body)
                            }
                            if (smsIntent.resolveActivity(packageManager) != null) {
                                startActivity(smsIntent)
                                result.success(true)
                            } else {
                                result.success(false)
                            }
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }

                    "openDialer" -> {
                        val number = call.argument<String>("number") ?: ""
                        if (number.isBlank()) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        try {
                            // Uses ACTION_DIAL (opens dialer only; never auto-places emergency calls)
                            val dialIntent = Intent(Intent.ACTION_DIAL, Uri.parse("tel:$number"))
                            if (dialIntent.resolveActivity(packageManager) != null) {
                                startActivity(dialIntent)
                                result.success(true)
                            } else {
                                result.success(false)
                            }
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }

                    "openDirections" -> {
                        val httpsUrl = call.argument<String>("url") ?: ""
                        val geoUrl = call.argument<String>("geoUrl") ?: ""
                        if (httpsUrl.isBlank()) {
                            result.success(
                                mapOf("success" to false, "error" to "Directions URL is empty.")
                            )
                            return@setMethodCallHandler
                        }

                        // 1. Discover installed map apps (Google Maps + any geo: handler) and try opening the HTTPS directions URL there first
                        val mapPackages = linkedSetOf<String>()
                        try {
                            val geoProbe = Intent(Intent.ACTION_VIEW, Uri.parse("geo:0,0"))
                            val resolved = packageManager.queryIntentActivities(
                                geoProbe,
                                PackageManager.MATCH_DEFAULT_ONLY
                            )
                            for (info in resolved) {
                                val pkg = info.activityInfo?.packageName
                                if (!pkg.isNullOrBlank()) {
                                    mapPackages.add(pkg)
                                }
                            }
                        } catch (_: Exception) {
                            // Ignore package query restrictions; direct package / browser fallback still runs
                        }
                        mapPackages.add("com.google.android.apps.maps")

                        for (pkg in mapPackages) {
                            try {
                                val mapHttpsIntent = Intent(Intent.ACTION_VIEW, Uri.parse(httpsUrl)).apply {
                                    setPackage(pkg)
                                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                }
                                startActivity(mapHttpsIntent)
                                result.success(mapOf("success" to true, "launchedVia" to "map_app"))
                                return@setMethodCallHandler
                            } catch (_: Exception) {
                                // Package not installed or does not handle HTTPS directions URL
                            }
                        }

                        // 2. Fallback to geo: URI for installed third-party map apps that only register geo:
                        if (geoUrl.isNotBlank()) {
                            try {
                                val geoIntent = Intent(Intent.ACTION_VIEW, Uri.parse(geoUrl)).apply {
                                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                }
                                startActivity(geoIntent)
                                result.success(mapOf("success" to true, "launchedVia" to "map_app"))
                                return@setMethodCallHandler
                            } catch (_: Exception) {
                                // No map app installed; fall back to opening HTTPS Google Maps URL in browser
                            }
                        }

                        // 3. Browser fallback: open Google Maps HTTPS directions URL in an installed web browser
                        val browserLaunched = tryLaunchHttpsUrl(httpsUrl)
                        if (browserLaunched) {
                            result.success(mapOf("success" to true, "launchedVia" to "browser"))
                        } else {
                            result.success(
                                mapOf(
                                    "success" to false,
                                    "error" to "No map app or web browser is available on this device to open directions."
                                )
                            )
                        }
                    }

                    "openUrl" -> {
                        val url = call.argument<String>("url") ?: ""
                        if (url.isBlank()) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        result.success(tryLaunchHttpsUrl(url))
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun tryLaunchHttpsUrl(url: String): Boolean {
        val uri = Uri.parse(url)
        return try {
            val browsableIntent = Intent(Intent.ACTION_VIEW, uri).apply {
                addCategory(Intent.CATEGORY_BROWSABLE)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(browsableIntent)
            true
        } catch (_: Exception) {
            try {
                val plainIntent = Intent(Intent.ACTION_VIEW, uri).apply {
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                }
                startActivity(plainIntent)
                true
            } catch (_: Exception) {
                false
            }
        }
    }
}

package com.maou.bodyplanapp.tracking

import android.content.Context
import android.location.Location
import android.os.SystemClock
import kotlin.math.cos
import kotlin.math.sin

/**
 * 演示用虚拟定位。
 *
 * 电脑上的 Android 模拟器通常拿不到 GPS 定位，户外运动页会一直停在“等待定位”，
 * 无法演示轨迹、距离与配速。开启虚拟定位后，位置来源换成这条按固定速度前进的环线，
 * 但精度校验、3 米去抖、超时断点、分段与去重仍然走 TrackingService 里的真实逻辑，
 * 所以距离、配速、地图轨迹与真实跑步的计算完全一致，只是坐标由本机生成。
 */
object SimulatedTrack {
    private const val PREFS = "bodyplan-simulated-track"
    private const val KEY_ENABLED = "enabled"

    const val PROVIDER = "bodyplan-simulated"

    /** 默认起点：河池学院（宜州）附近，城市路网区域，底图有街道细节。 */
    const val ORIGIN_LAT = 24.4945
    const val ORIGIN_LON = 108.6480

    /** 前进速度（米/秒），约 9.4 公里/小时，接近慢跑。 */
    const val SPEED_MPS = 2.6

    /** 环线半径（米），一圈约 565 米，大约 3.6 分钟跑完一圈。 */
    private const val RADIUS_M = 90.0

    private const val METERS_PER_DEG_LAT = 111320.0

    fun isEnabled(context: Context): Boolean =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getBoolean(KEY_ENABLED, false)

    fun setEnabled(context: Context, enabled: Boolean) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putBoolean(KEY_ENABLED, enabled).apply()
    }

    /**
     * 已前进 [distanceM] 米时所在的坐标：环线匀速前进，叠加轻微横向摆动，
     * 让轨迹不像圆规画出来的，避免被当成“完美圆”的假数据。
     */
    fun locationAt(distanceM: Double): Location {
        val angle = distanceM / RADIUS_M
        val wobble = sin(distanceM / 7.0) * 0.9
        val north = RADIUS_M * sin(angle) + wobble * cos(angle)
        val east = RADIUS_M * cos(angle) - wobble * sin(angle)
        val lat = ORIGIN_LAT + north / METERS_PER_DEG_LAT
        val lon = ORIGIN_LON + east / (METERS_PER_DEG_LAT * cos(Math.toRadians(ORIGIN_LAT)))
        return Location(PROVIDER).apply {
            latitude = lat
            longitude = lon
            accuracy = 4.0f
            speed = SPEED_MPS.toFloat()
            time = System.currentTimeMillis()
            elapsedRealtimeNanos = SystemClock.elapsedRealtimeNanos()
        }
    }
}

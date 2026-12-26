# EdhXit: ofusca tudo, menos o que o Android/JS chama pelo nome
-keep class com.starplay.edhxit.MainActivity { *; }
-keep class com.starplay.edhxit.OverlayService { *; }
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}
-dontwarn **

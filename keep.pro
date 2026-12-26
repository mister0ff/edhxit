# EdhXit: ofusca tudo, menos o que o Android/JS chama pelo nome
-keep class com.starplay.edhxit.MainActivity { *; }
-keep class com.starplay.edhxit.OverlayService { *; }
-keep class com.starplay.edhxit.GameActivity { *; }
-keep class com.starplay.edhxit.MainActivity$* { *; }
-keepattributes RuntimeVisibleAnnotations,AnnotationDefault,InnerClasses,EnclosingMethod
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}
-dontwarn **

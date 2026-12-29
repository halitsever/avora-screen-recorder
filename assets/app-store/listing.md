# App Store listing

What goes into App Store Connect. The limits are Apple's: name and subtitle 30 characters, promotional text 170, keywords 100 bytes, description 4000. "Avora" alone is taken by another app. Other companies' names stay out of the name, subtitle and keywords.

## English (U.S.), the primary language

| Field | Text |
|---|---|
| Name | Avora Screen Recorder |
| Subtitle | Zooms in on every click |
| Promotional text | Record your screen and get a video that already zooms in where you click, with a smooth pointer, your voice and captions. |
| Keywords | `demo,tutorial,capture,video,zoom,captions,webcam,gif,editor,mcp,presentation,audio` |

Description:

```text
Avora records your Mac's screen and zooms in where you click, so people can follow what you do without any editing.

RECORD
- The whole screen, one window or an area. A window stays in the video when you move it or cover it.
- Your microphone, the Mac's own sound and your camera.
- Pause, resume or start over from any app with a shortcut.

ZOOMS AND POINTER
- Every click becomes a zoom that starts just before it. Clicks close together share one.
- The pointer is drawn again in the finished video, larger and smoother.
- Show the keyboard shortcuts you press, if you like.

EDIT
- Cut, change speed, crop, and move, resize or remove any zoom.
- Blur private details and faces.
- Write captions from what you say. Burn them in or save an .srt file.

EXPORT
- MP4 (H.264 or HEVC), ProRes or GIF, up to 4K.
- 16:9, square, 4:5 or 9:16.
- Backdrops, corners and shadow, or none at all. Save a look and use it again.

FOR AI ASSISTANTS
Avora has an MCP server, off until you turn it on. An assistant on your Mac can then start and stop a recording, read the transcript and export the video.

PRIVATE
Recordings stay on your Mac. Avora has no account, no ads and no analytics. It is open source, so anyone can check this.
```

## Turkish

| Field | Text |
|---|---|
| Name | Avora Ekran Kaydedici |
| Subtitle | Tıkladığın yere yakınlaşır |
| Promotional text | Ekranını kaydet. Tıkladığın yerlere yakınlaşan, imleci akıcı, sesli ve altyazılı bir video hazır olsun. |
| Keywords | `ekran kaydı,video,demo,eğitim,zoom,altyazı,kamera,gif,ses,düzenleme,sunum` |

Description:

```text
Avora Mac'inin ekranını kaydeder ve tıkladığın yere yakınlaşır. İzleyenler ne yaptığını kolayca takip eder, videoyu ayrıca düzenlemen gerekmez.

KAYIT
- Bütün ekran, tek bir pencere ya da seçtiğin alan. Pencereyi taşısan da üstünü kapatsan da videoda kalır.
- Mikrofonun, Mac'in kendi sesi ve kameran.
- Kısayolla her uygulamadan duraklat, sürdür ya da baştan al.

YAKINLAŞMA VE İMLEÇ
- Her tıklama, hemen öncesinde başlayan bir yakınlaşmaya dönüşür. Birbirine yakın tıklamalar tek yakınlaşmada toplanır.
- İmleç bitmiş videoda daha büyük ve daha akıcı çizilir.
- İstersen bastığın klavye kısayolları da görünür.

DÜZENLEME
- Kes, hızını değiştir, kırp. Yakınlaşmaları taşı, uzat ya da sil.
- Özel bilgileri ve yüzleri bulanıklaştır.
- Söylediklerinden altyazı çıkar. Videoya göm ya da .srt olarak kaydet.

DIŞA AKTARMA
- MP4 (H.264 ya da HEVC), ProRes ya da GIF, 4K'ya kadar.
- 16:9, kare, 4:5 ya da 9:16.
- Arka plan, köşe ve gölge ekle ya da hiçbirini kullanma. Beğendiğin görünümü kaydedip yeniden kullan.

YAPAY ZEKÂ ASİSTANLARI İÇİN
Avora'nın bir MCP sunucusu var, sen açana kadar kapalı durur. Açınca Mac'indeki asistan kaydı başlatıp durdurabilir, konuşma metnini okuyabilir ve videoyu dışa aktarabilir.

GİZLİLİK
Kayıtların Mac'inde kalır. Hesap, reklam ve analiz yoktur. Avora açık kaynaktır, bunu isteyen herkes kontrol edebilir.

Uygulamanın arayüzü İngilizcedir.
```

## The rest of the form

| Field | Value |
|---|---|
| Bundle ID | `app.avora.Avora` |
| Primary category | Photo & Video |
| Secondary category | Productivity |
| Privacy policy URL | https://projects.halit.org/avora-screen-recorder/privacy |
| Support URL | https://github.com/halitsever/avora-screen-recorder/issues |
| Marketing URL | https://projects.halit.org/avora-screen-recorder/ |
| App privacy | Data Not Collected |
| Encryption | None, already answered by `ITSAppUsesNonExemptEncryption` |
| Screenshots | The JPEG files in this folder, 2880 x 1800 |

## Notes for App Review

```text
Avora is a menu bar app. After launch, look for its icon at the right end of the menu bar. Choose "Open Avora..." there for the main window. No account is needed.

To try it: choose Record Screen from the menu. macOS asks for Screen Recording the first time; allow it in System Settings > Privacy & Security > Screen & System Audio Recording and start again. Click around in any app, then choose Stop Recording. The video, with a zoom on each click, is saved to Movies/Avora and opens in the editor.

Why it uses each access:
- Screen Recording: the recording itself. The menu bar shows a timer while it runs.
- Movies folder: finished videos are saved to Movies/Avora.
- Microphone, Camera, Speech Recognition: only when the user turns on sound, the camera bubble or captions.
- Input Monitoring: only when the user turns on "Show keyboard shortcuts" or "Note when you type" in Settings > Captions & Keys. A listen-only event tap runs during a recording. Shortcuts such as Cmd-C are kept to draw them in the video. Plain typing is never kept, only the time of a key press.

Settings > MCP lets an AI assistant on the same Mac control Avora. It is off by default, uses a local socket inside the app's own container and opens no network port. The app makes no network connections of its own.
```

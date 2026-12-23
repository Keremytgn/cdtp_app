# ÇDTP değerlendirme uygulaması: ilk sürüm

Robot ve kamera verisi şu an **sahte**. Ekranlar, geçti/kaldı kararı ve rapor gerçek.

## İlk çalıştırma (Windows)

1. Flutter SDK'yı kur: https://docs.flutter.dev/get-started
2. Bu klasörü `C:\cdtp_app` olarak çıkar. Yolda Türkçe karakter ya da boşluk olmasın.
3. O klasörde terminal aç ve sırayla çalıştır:

```
flutter create --project-name cdtp_app --platforms=web,windows,ios .
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

İlk komut yalnızca eksik platform klasörlerini ekler, `lib` içindeki kodu değiştirmez.
Chrome burada sadece deneme ekranıdır; son ürün iPhone uygulaması olacak.

## Neyi denemelisin

Her görevi üç senaryoyla çalıştır: Başarılı, Başarısız, Bağlantı kopar.
Test ekranının altındaki listeden seçilir. Sonra sağ üstten kayıtlara bak.

## Robotun kodu belli olunca

`lib/robot/robot_kaynagi.dart` sınıfından türeyen bir `BleRobot` yazılır ve
`lib/main.dart` içinde `SahteRobot` yerine verilir. Robotun saniyede bir
göndermesi gerekenler: eğim, şarj oluyor mu, pil yüzdesi, mod.

## Bizim seçtiğimiz sınırlar

Şartnamede olmayanlar `lib/degerlendirme/degerlendirici.dart` içindeki
`Sinirlar` sınıfında ayrı yazıldı: 40° üstü eğim düşme sayılır, 3 sn durunca
yönlendirme testi biter, zaman aşımı süreleri. Robotla denerken gözden geçirin.

## Henüz yok

Gerçek Bluetooth, gerçek kamera takibi, video kaydı, iPhone derlemesi. 

## Bilinen sınırlar

- Chrome sekmesi arka plana alınırsa zamanlayıcılar yavaşlar ve test "bağlantı koptu"
  diye kalabilir. Denerken sekmeyi açık tut.
- Kayıt özeti, uygulama içinden ya da dosyada yapılan basit değişikliği yakalar.
  Kodu bilen birinin tüm zinciri yeniden hesaplamasını engellemez.

# AutoFolder

Dosyalarinizi otomatik olarak uygun klasorlere duzenleyen, hafif ve bagimsiz bir Windows uygulamasi.

**Hicbir ek program veya kurulum gerektirmez** — Windows ile birlikte gelen PowerShell uzerinde calisir.

---

## Ozellikler

- **Otomatik Dosya Duzenleme**: Belgeler, tablolar, gorseller, muzik, video ve arsiv dosyalarini otomatik olarak siniflandirir
- **Modern Koyu Tema GUI**: Sik ve goze hos gelen arayuz
- **System Tray Destegi**: Kapatinca arka planda calisir, sag tikla menu ile erisim
- **Tek Tikla Calistirma**: `AutoFolder.bat` dosyasina cift tiklayin, hepsi bu
- **Guvenli**: Dosyalar sadece siz "Duzenle" butonuna basinca tasinir, otomatik tasinmaz
- **Onay Diyalogu**: Dosyalar tasinmadan once onayiniz istenir

## Kategori Eslestirmeleri

| Kategori | Uzantilar | Hedef Klasor |
|---|---|---|
| Belgeler | .doc, .docx, .pdf, .txt, .rtf, .odt, .pptx, .ppt, .epub | Belgelerim |
| Tablolar (Excel) | .xls, .xlsx, .csv, .xlsm, .xlsb, .ods | Indirilenler |
| Gorseller | .jpg, .jpeg, .png, .gif, .bmp, .svg, .ico, .webp, .tiff, .psd | Resimlerim |
| Muzik & Ses | .mp3, .wav, .flac, .aac, .ogg, .wma, .m4a, .opus | Muziklerim |
| Videolar | .mp4, .avi, .mkv, .mov, .wmv, .flv, .webm, .m4v | Videolarim |
| Sikistirilmis | .zip, .rar, .7z, .tar, .gz, .bz2 | Indirilenler |

## Kurulum

1. Bu repoyu indirin veya klonlayin:
   ```
   git clone https://github.com/Arda850808/AutoFolder
   ```
2. `AutoFolder.bat` dosyasina cift tiklayin
3. Hepsi bu kadar!

## Kullanim

### Temel Kullanim
1. `AutoFolder.bat` cift tiklayin — uygulama acilir
2. Kaynak klasoru secin (varsayilan: Masaustu)
3. **DUZENLE** butonuna basin veya menu > Islemler > Duzenle
4. Onay dialogunda "Evet" deyin
5. Dosyalariniz otomatik olarak uygun klasorlere tasinir

### System Tray
- Uygulamayi kapattiginizda, arka planda system tray'de calisir
- Tray ikonuna **sag tiklayin**:
  - **Oto Duzen**: Dosyalari hemen duzenler
  - **Kapat**: Uygulamayi tamamen kapatir
- Tray ikonuna **cift tiklayin**: Ana pencereyi tekrar acar

### Kisayol Tuslari
| Kisayol | Islem |
|---|---|
| `F5` | Duzenle |
| `Ctrl+H` | Gizle (Tray'e gonder) |
| `Alt+F4` | Cikis |

## Sistem Gereksinimleri

- Windows 7 veya uzeri
- Baska hicbir sey gerekmez!

## Lisans

MIT License — detaylar icin [LICENSE](LICENSE) dosyasina bakin.
"# AutoFolder" 

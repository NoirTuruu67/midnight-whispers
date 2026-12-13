# Midnight Whispers · Шөнө дундын яриа

**Нэгдүгээр шөнө — Гурав дахь тогшилт**  
Улаанбаатарын зах, 2007 оны нэгдүгээр сар. Тэмүүлэн эмээгийнхээ байшинд ганц хонохоор иржээ. Шөнө дунд радио өөрөө асав.

![Тоглоомын үндсэн цэс](docs/night.jpg)

## Тоглох

Windows 64 битийн хувилбарт MidnightWhispers.exe файлыг нээнэ. Эх кодоос ажиллуулах бол Godot 4.5.1 дээр project.godot файлыг нээгээд импорт дуусмагц F5 дарна. Эхний шөнө гурван өөр төгсгөлтэй. Дараагийн зургаан шөнө зохиолын шатанд байна.

| Товч | Үйлдэл |
|---|---|
| WASD, хулгана | Алхах, эргэн харах |
| Shift, Ctrl | Хурдлах, суух |
| E, R | Ашиглах, ажиглах |
| F | Гар чийдэн |
| Q дарж барих | Чагнах, дараагийн зорилгын зүгийг мэдэх |
| Tab | Тэмдэглэл, эд зүйлс, сонссон яриа |
| F11 | Бүтэн дэлгэц солих |
| Esc | Түр зогсоох, цонх хаах |
| ↑ ↓ Enter, хулгана | Цэснээс сонгох |
| ← → | Тохиргоо, радионы дууны хүч |
| A / D | Радионы долгион тааруулах |
| Space | Нэвтрүүлгийн дараагийн мөр |

Ширээн дээрх захиаг чиглүүлээд E дар. Долгионоо тааруулсны дараа «Сонсох» гэдгийг сонгоно. Хөршөөс хоёр өөр асуулт асуусны дараа хаалгаа тайлах эсэхээ шийдээрэй. Хариугаа түр азнаж, гэр дотроос баримт хайж болно. Үндсэн зорилгоо мартвал Tab дар. Хуучин нэвтрүүлгүүдийн давтамж гал тогооны хуанли дээр бий.

![Зочны өрөө](docs/interior.jpg)

## Development

Run these commands from the repository with Godot 4.5.1 on PATH. The editor can also import and run the project directly.

```sh
godot --headless --import
godot --headless --script res://tests/suite.gd
godot
godot --headless --export-release "Windows Desktop" ../MidnightWhispers.exe
```

Use the matching Windows export templates for the last command. The game works offline. Dialogue has Mongolian subtitles with temporary synthetic vocal textures. Start at moderate volume. Visual interference, motion, brightness and volume are adjustable.

See [development and QA](DEVELOPMENT.md), [art and audio credits](ASSET_MANIFEST.md), [game design](GAME_DESIGN.md) and [story notes with spoilers](STORY_BIBLE.md).

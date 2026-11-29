# Kompyuterlarni masofadan o'chirish va yoqish (Wake-on-LAN)

## Qanday ishlaydi
- **O'chirish** — dashboardda hodim kompyuteri oynasidagi **⏻ O'chirish** (yoki Telegram `/pc`). Agent Windows'ni
  to'liq o'chiradi (`shutdown /s`, hodim ekranida 60 soniya ogohlantirish; shu vaqt ichida **✋ Bekor qilish** mumkin).
- **Yoqish** — o'chgan kompyuter o'zini yoqa olmaydi. Shu ofis tarmog'idagi **yoniq** kompyuter agenti unga
  "uyg'ot" signalini (magic packet) yuboradi. Dashboard: o'chiq ekran plitkasidagi **⚡ Yoqish**, kompyuter oynasidagi
  **⚡ Yoqish** yoki **⚡ Hammasini yoqish**; Telegram: `/pc` → kompyuter → ⚡ Yoqish. Yonganda Telegram'ga xabar keladi.
- Rahbar kompyuteri boshqa xonada / boshqa tarmoqda bo'lishi muhim emas — signalni hodimlar tarmog'idagi yoniq
  kompyuter yuboradi. Ofisda kamida **bitta kompyuter (agent 2.0) yoniq** turishi kerak.

## Shartlar
1. Kompyuter tarmoqqa **kabel (Ethernet)** bilan ulangan. Wi‑Fi'da ishlamaydi — bunday kompyuterga smart rozetka kerak.
2. Agent **2.0+** (o'zi yangilanadi). Kompyuter oynasida "Masofadan yoqish: ..." qatori holatni ko'rsatadi.
3. Windows sozlamasi — har kompyuterda **bir marta** (pastda).
4. BIOS sozlamasi — har kompyuterda **bir marta** (pastda).

## 1. Windows sozlamasi (5 daqiqa)
Hodim kompyuterida: Пуск → PowerShell → o'ng tugma → **Запуск от имени администратора**, so'ng:

```
irm https://gigantbuxgalter.com/agent/wol.ps1 | iex
```

Skript tarmoq kartasida "Wake on Magic Packet"ni yoqadi, kartaga kompyuterni uyg'otishga ruxsat beradi va
"Быстрый запуск" (Fast Startup)ni o'chiradi. Oxirida "Tayyor" va karta nomi chiqadi.

## 2. BIOS sozlamasi
Kompyuterni qayta yoqing va darhol **Del** (ba'zilarida **F2**) ni bir necha marta bosing. Kerakli bandlar
(nomi anakartga qarab farq qiladi, odatda *Advanced → APM / Power Management* bo'limida):

| Anakart | Yoqish kerak | O'chirish kerak |
|---|---|---|
| ASUS | Power On By PCI-E → **Enabled** | ErP Ready → **Disabled** |
| MSI | Resume By PCI-E Device / Wake Up Event By → **Enabled** | ErP Ready → **Disabled** |
| Gigabyte | Wake on LAN / PME Event Wake Up → **Enabled** | ErP → **Disabled** |
| ASRock | PCIE Devices Power On → **Enabled** | Deep Sleep → **Disabled** |
| HP / Dell / Lenovo (ofis) | Wake on LAN → **Enabled** (LAN only) | Deep Sleep / S5 Power Saving → **Disabled** |

**F10** → Save & Exit.

## 3. Tekshirish
1. Dashboardda kompyuter oynasida "Masofadan yoqish: Kabel orqali · tayyor" chiqsin.
2. **⏻ O'chirish** bosing, kompyuter o'chguncha kuting (1–2 daqiqa).
3. **⚡ Yoqish** bosing — 1–2 daqiqada kompyuter yonadi, agent onlayn bo'ladi va Telegram'ga "kompyuter yondi" keladi.

Yonmasa: kabel ulanganmi (o'chiq kompyuterda tarmoq porti chirog'i yonib turishi kerak), BIOS'da ErP o'chirilganmi,
kompyuter elektrdan uzilmaganmi (uzilsa — birinchi marta tugmadan yoqiladi; BIOS'da "Restore on AC Power Loss → Power On"
qo'yish mumkin).

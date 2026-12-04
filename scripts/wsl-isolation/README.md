🇹🇷 **Türkçe** · 🇬🇧 [English](README.en.md)

# Ajan için WSL izolasyonu (Windows)

> **Yapay zekâ ajanı için:** bu bir şablon. `<köşeli parantez>` içindeki her
> değeri kullanıcıya sor, `create_distro.ps1`'in yazdırdığı PLAN'ı göster ve
> YES'i **kullanıcının kendisi** yazsın. Sade bir dille açıkla: "Ajanın kendi
> Linux kutusunda yaşayacak. Sadece tek bir klasörü görecek, Windows programı
> başlatamayacak ve yönetici olamayacak." Kullanıcının günlük kullandığı
> distroyu asla yeniden kullanma.

Neden: bkz. `SECURITY.md` §2. Varsayılan bir WSL distrosu bütün sürücüleri
okuyabilir ve Windows programlarını başlatabilir; web sayfası ya da mesaj
okuyan bir ajan bunu yapabilmemeli.

## Kullanıcıya sorulacak değerler

| Yer tutucu | Örnek | Notlar |
| --- | --- | --- |
| `<name>` | `agent-box` | yeni distro adı; henüz var olmamalı (`wsl -l -v`) |
| `<X:\path\for\distro-disk>` | `D:\WSL\agent-box` | boş alanı olan bir sürücü (~5 GB + ajanın) |
| `<X:\path\to\agent-workspace>` | `D:\Agents\workspace` | ajanın göreceği tek klasör; sırları ve kişisel dosyaları buraya koyma |
| `<linux-username>` | `agent` | küçük harf; bu kullanıcıya sudo verilmez |

## Adımlar

1. **Oluştur** (kullanıcı çalıştırır, ~1 GB indirme):
   `powershell -ExecutionPolicy Bypass -File create_distro.ps1 -DistroName <name> -Location '<X:\path\for\distro-disk>' -Workspace '<X:\path\to\agent-workspace>' -LinuxUser <linux-username>`
2. **Ajanını içeri kur.** Ya `<linux-username>` olarak sıfırdan kur
   (`wsl -d <name>`), ya da sadece program dosyalarını başka bir distrodan,
   byte'ları bozmayan bir pipe ile kopyala (PowerShell 5.1'de değil
   `cmd.exe`'de; PowerShell 5.1 binary akışları yeniden kodlar):
   `cmd /c "wsl -d <old-distro> --exec tar -C /home/<old-user> -cf - <program-dirs> | wsl -d <name> --exec tar -C /home/<linux-username> -xf -"`
   Sadece program dosyalarını ve ayarları kopyala — sohbet geçmişini, oturum
   klasörlerini (`~/.claude`, `~/.ssh`, bulut CLI'ları) ya da bot token'larını
   **değil**. Program mutlak yollar saklıyorsa home yolu aynı kalmalı (aynı
   kullanıcı adı).
3. **Sırlar:** model sunucusu anahtarı ajanın `.env` dosyasına izin `600` ile,
   pipe üzerinden girer; böylece hiçbir komut satırında ya da logda görünmez.
4. **Kontrol çalıştırması (açığı bilinen):** kabul testini önce **normal**
   distronda çalıştır. Başarısızlık raporlamalı; orada geçiyorsa test bozuktur.
   `powershell -ExecutionPolicy Bypass -File acceptance.ps1 -DistroName <your-normal-distro> -Workspace '<X:\path\to\agent-workspace>'`
5. **Gerçek çalıştırma:** aynı komut, `-DistroName <name>` ile (ajan kurulunca
   `-AgentCmd`, `-EnvFile`, `-ModelUrl` ekle). `ACCEPTED` yazdırmalı.

## Testin kontrol ettikleri

Normal kullanıcı, yönetici grubu yok, `sudo` reddediliyor · Windows'tan sadece
`/workspace` bağlı ve `/mnt` altında hiçbir şey yok · Windows'ta yazılan bir
dosya içeriden görünüyor · `/workspace` yazılabilir · gerçek bir Windows
programı (`whoami.exe`) **çalışamıyor** · `PATH`'te Windows klasörü yok · oturum
klasörü yok · `.env` izni 600 · ajan başlıyor · model sunucusuna erişiliyor.

Saha notu: `WSLInterop` binfmt dosyası interop kapalıyken bile vardır ve
`enabled` yazar; bu yüzden test o bayrağı okumak yerine gerçek bir `.exe`
çalıştırır.

## Geri alma

Diğer distroların asla değişmez. Ajan distrosunu kaldırmak için:
`wsl --unregister <name>` — **bu, diskini kalıcı olarak siler**; içinde
ihtiyacın olan bir şey olmadığından emin ol. Sonra
`<X:\path\for\distro-disk>` klasörünü kaldır. Çalışma klasörü Windows'ta kalır.

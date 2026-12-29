# ==============================================================================
# BVA2001 – VERİ GÖRSELLEŞTİRME VE RAPORLAMA UYGULAMA ÖDEVİ
# Konu: Formula 1 Dünya Şampiyonası (1950–2024) Verilerinin R ile Analizi
# ==============================================================================

# Gerekli paketlerin yüklenmesi (dplyr, tidyr, stringr, ggplot2 vb. içerir)
library(tidyverse)

# ==============================================================================
# Adım 1 – Veriyi Tanıma
# ==============================================================================
# Araştırma Soruları (Yorum olarak):
# 1) 1950-2024 arasında en çok yarış kazanan pilotlar kimlerdir ve milliyet dağılımı nasıldır?
# 2) Son 5 yılda (2020-2024) büyük 4 takımın (Red Bull, Mercedes, Ferrari, McLaren) puan trendi nasıl değişmiştir?
# 3) 75 yılda Formula 1 araçlarının mekanik dayanıklılığı ve yarışı tamamlama oranı nasıl evrilmiştir?
# 4) Başlangıç sırası (grid), bitiş sırası (positionOrder), hız ve puan arasında nasıl bir ilişki vardır?

# 1.1 Portable data loading (CSV files are stored in ../data/raw)
# Run this script from the project root or open the .Rproj file first.

library(tidyverse)

data_dir <- file.path("data", "raw")
if (!dir.exists(data_dir)) {
  # Fallback when the script is run with the working directory set to r/
  data_dir <- file.path("..", "data", "raw")
}
if (!dir.exists(data_dir)) {
  stop("Could not find data/raw. Open the project root as the working directory.")
}

read_f1_csv <- function(file) {
  readr::read_csv(file.path(data_dir, file), na = c("", "NA", "\\N"), show_col_types = FALSE)
}

circuits              <- read_f1_csv("circuits.csv")
constructor_results  <- read_f1_csv("constructor_results.csv")
constructor_standings<- read_f1_csv("constructor_standings.csv")
constructors          <- read_f1_csv("constructors.csv")
driver_standings      <- read_f1_csv("driver_standings.csv")
drivers               <- read_f1_csv("drivers.csv")
lap_times             <- read_f1_csv("lap_times.csv")
pit_stops             <- read_f1_csv("pit_stops.csv")
qualifying            <- read_f1_csv("qualifying.csv")
races                 <- read_f1_csv("races.csv")
results               <- read_f1_csv("results.csv")
seasons               <- read_f1_csv("seasons.csv")
sprint_results        <- read_f1_csv("sprint_results.csv")
status                <- read_f1_csv("status.csv")

# 1.2 Ham ana tablonun (results) boyut, yapı, ilk satır ve özet istatistik incelemesi
print(dim(results))       # Satır ve sütun sayısı
str(results)              # Değişken türleri ve örnek değerler
print(head(results, 5))   # İlk 5 gözlem
print(summary(results[, c("grid", "positionOrder", "points", "laps")])) # Temel özet istatistikler

# 1.3 Kategorik değişkenlerin factor() ile faktöre çevrilmesi
# Takım milliyetlerini ve sürücü milliyetlerini faktör tipine dönüştürme
constructors$nationality <- factor(constructors$nationality)
drivers$nationality      <- factor(drivers$nationality)
print(head(levels(constructors$nationality), 10))

# ==============================================================================
# Adım 2 – Temizleme ve Metin İşleme
# ==============================================================================

# 2.1 Eksik değerlerin tespiti (is.na, sum, colSums)
# Ham verideki gerçek NA sayılarının sütun bazında kontrolü
print(sum(is.na(results)))
print(colSums(is.na(results)))

# 2.2 Regex ve na_if() ile "\\N" metinsel eksik değerlerinin gerçek NA'ya çevrilmesi
# F1 veri setinde eksik değerler "\\N" metni olarak tutulduğu için önce NA yapılır, sonra sayıya çevrilir
results_temiz <- results %>%
  mutate(
    fastestLapSpeed_num = as.numeric(na_if(as.character(fastestLapSpeed), "\\N")),
    rank_num            = as.numeric(na_if(as.character(rank), "\\N")),
    position_num        = as.numeric(na_if(as.character(position), "\\N"))
  )

# Temizlik sonrası yeni sayısal sütunlardaki eksik değer sayıları
print(colSums(is.na(results_temiz[, c("fastestLapSpeed_num", "rank_num", "position_num")])))

# 2.3 stringr fonksiyonları (str_squish, str_c, str_detect, str_length) ile metin temizliği
# Pilot ad ve soyadlarındaki fazla boşluklar temizlenip tam ad oluşturulur;
# Regex ("^[A-Z]{3}$") ile yalnızca geçerli 3 büyük harfli pilot kodları korunur
drivers <- drivers %>%
  mutate(
    tam_ad    = str_c(str_squish(forename), str_squish(surname), sep = " "),
    kod_temiz = if_else(str_detect(as.character(code), "^[A-Z]{3}$"), as.character(code), NA_character_)
  )

print(head(drivers$tam_ad, 5))
print(mean(str_length(drivers$tam_ad))) # Pilot isimlerinin ortalama karakter uzunluğu
print(sum(is.na(drivers$kod_temiz)))    # 3 harfli kodu olmayan eski dönem pilot sayısı

# 2.4 Küme İşlemleri: Pilot ve takım milliyetlerinin karşılaştırılması
pilot_ulkeler <- unique(as.character(drivers$nationality))
takim_ulkeler <- unique(as.character(constructors$nationality))

print(intersect(pilot_ulkeler, takim_ulkeler)) # Hem pilotu hem takımı olan ülkeler
print(setdiff(takim_ulkeler, pilot_ulkeler))   # Takımı olup hiç pilotu olmayan ülkeler

# 2.5 status tablosunda Regex (VEYA |) ile yarış bitirme / arıza kategorisi oluşturma
status_kat <- status %>%
  mutate(
    durum_grubu = case_when(
      str_detect(status, "^Finished$") ~ "Yarışı Tamamladı",
      str_detect(status, "^\\+\\d+ Lap") ~ "Tur Yiyerek Tamamladı",
      str_detect(status, "Engine|Gearbox|Transmission|Hydraulic|Electrical|Brakes|Suspension|Clutch") ~ "Mekanik Arıza",
      str_detect(status, "Accident|Collision|Spun off|Damage|Puncture") ~ "Kaza / Temas",
      TRUE ~ "Diğer"
    )
  )

print(table(status_kat$durum_grubu))

# ==============================================================================
# Adım 3 – dplyr ve tidyr ile Düzenleme
# ==============================================================================

# 3.1 İlişkisel tabloların select() ile hazırlanması ve left_join() ile birleştirilmesi
yarislar_kisa <- races %>% select(raceId, yil = year, round, circuitId, yaris_adi = name, tarih = date)
pilotlar_kisa <- drivers %>% select(driverId, tam_ad, pilot_ulke = nationality, kod_temiz)
takimlar_kisa <- constructors %>% select(constructorId, takim_adi = name, takim_ulke = nationality)
pistler_kisa  <- circuits %>% select(circuitId, pist_adi = name, pist_ulke = country)

f1_ana <- results_temiz %>%
  left_join(yarislar_kisa, by = "raceId") %>%
  left_join(pilotlar_kisa, by = "driverId") %>%
  left_join(takimlar_kisa, by = "constructorId") %>%
  left_join(pistler_kisa,  by = "circuitId") %>%
  left_join(status_kat,    by = "statusId") %>%
  mutate(
    # Yarış bitiş kategorisini anlamlı sıra ile faktöre çevirme
    durum_grubu = factor(
      durum_grubu,
      levels = c(
        "Yarışı Tamamladı",
        "Tur Yiyerek Tamamladı",
        "Mekanik Arıza",
        "Kaza / Temas",
        "Diğer"
      )
    )
  )

# Birleştirilmiş ana tablonun genel kapsam kontrolleri
print(dim(f1_ana))
print(levels(f1_ana$durum_grubu))
print(range(f1_ana$yil))
print(n_distinct(f1_ana$tam_ad))
print(n_distinct(f1_ana$takim_adi))

# 3.2 anti_join(): Pit stop verisi olmayan pilotların tespiti (2011 öncesi dönem kontrolü)
pit_olmayan_pilot <- drivers %>%
  anti_join(pit_stops, by = "driverId")
print(nrow(pit_olmayan_pilot))

# 3.3 Özet Tablo 1 (filter + group_by + summarise): En çok yarış kazanan ilk 8 pilot
en_cok_kazananlar <- f1_ana %>%
  filter(positionOrder == 1) %>%
  group_by(tam_ad, pilot_ulke) %>%
  summarise(
    galibiyet    = n(),
    takim_sayisi = n_distinct(takim_adi),
    .groups      = "drop"
  ) %>%
  slice_max(galibiyet, n = 8)

print(en_cok_kazananlar)

# 3.4 Özet Tablo 2 (across): Modern dönemde (2014–2024) en başarılı 5 takım
top5_takim <- f1_ana %>%
  filter(yil >= 2014) %>%
  group_by(takim_adi) %>%
  summarise(
    toplam_puan = sum(points, na.rm = TRUE),
    galibiyet   = sum(positionOrder == 1),
    across(
      c(points, fastestLapSpeed_num),
      list(ort = ~ round(mean(.x, na.rm = TRUE), 2))
    ),
    .groups = "drop"
  ) %>%
  slice_max(toplam_puan, n = 5)

print(top5_takim)

# 3.5 arrange() kullanımı: 2020 sonrası tek yarışta en yüksek puan toplayan ilk 10 performans
f1_ana %>%
  filter(yil >= 2020) %>%
  select(yil, yaris_adi, tam_ad, takim_adi, grid, positionOrder, points) %>%
  arrange(desc(points), positionOrder) %>%
  head(10) %>%
  print()

# 3.6 tidyr ile yeniden şekillendirme: pivot_wider() ve pivot_longer()
# Büyük 4 takımın 2020-2024 yıllık puanlarını önce geniş tabloya, sonra grafik için uzun formata çevirme
takim_yil_genis <- f1_ana %>%
  filter(yil >= 2020, takim_adi %in% c("Red Bull", "Mercedes", "Ferrari", "McLaren")) %>%
  group_by(takim_adi, yil) %>%
  summarise(puan = sum(points, na.rm = TRUE), .groups = "drop") %>%
  pivot_wider(names_from = yil, values_from = puan, values_fill = 0)

print(takim_yil_genis)

takim_yil_uzun <- takim_yil_genis %>%
  pivot_longer(cols = -takim_adi, names_to = "yil", values_to = "puan") %>%
  mutate(yil = as.numeric(yil))

print(head(takim_yil_uzun, 6))

# 3.7 Özet Tablo 3: Yarış bitiş durumlarının sayısal ve yüzdelik dağılımı
f1_ana %>%
  count(durum_grubu, sort = TRUE) %>%
  mutate(yuzde = round(n / sum(n) * 100, 1)) %>%
  print()

# ==============================================================================
# Adım 4 – Görselleştirme (Temel R Grafikleri ve ggplot2)
# ==============================================================================

# Grafik kenar boşluklarının ayarlanması
par(mar = c(5, 4, 3, 1))

# 4.1 Grafik 1 (Temel R - Histogram): En hızlı tur hızlarının dağılımı
hist(
  f1_ana$fastestLapSpeed_num,
  breaks = 30,
  col    = "steelblue",
  border = "white",
  main   = "F1 Tarihinde En Hızlı Tur Hızlarının Dağılımı (km/s)",
  xlab   = "En Hızlı Tur Hızı (km/s)",
  ylab   = "Gözlem Sayısı"
)

# 4.2 Grafik 2 (Temel R - Kutu Grafiği / Boxplot): Bitiş durumuna göre başlangıç sırası
boxplot(
  grid ~ durum_grubu,
  data = f1_ana %>% filter(grid > 0, grid <= 26),
  col  = c("seagreen3", "skyblue", "orange", "salmon", "gray80"),
  las  = 2,
  main = "Bitiş Durumuna Göre Başlangıç Sırası (Grid) Dağılımı",
  xlab = "",
  ylab = "Başlangıç Sırası (Grid)"
)

# 4.3 Grafik 3 (ggplot2 - Sütun Grafiği / geom_col): En çok yarış kazanan 8 pilot
p1_pilotlar <- ggplot(en_cok_kazananlar, aes(x = galibiyet, y = reorder(tam_ad, galibiyet), fill = pilot_ulke)) +
  geom_col() +
  geom_text(aes(label = galibiyet), hjust = -0.2, size = 3.5, fontface = "bold") +
  xlim(0, 120) +
  labs(
    title    = "Formula 1 Tarihinde En Çok Yarış Kazanan 8 Pilot",
    subtitle = "1950 - 2024 Dönemi (Toplam Galibiyet Sayısı)",
    x        = "Galibiyet Sayısı",
    y        = NULL,
    fill     = "Milliyet"
  ) +
  theme_minimal()

print(p1_pilotlar)

# 4.4 Grafik 4 (ggplot2 - Çizgi Grafiği / geom_line): Büyük 4 Takımın 2020–2024 puan savaşı
p2_takim_trend <- ggplot(takim_yil_uzun, aes(x = yil, y = puan, color = takim_adi, group = takim_adi)) +
  geom_line(linewidth = 1.3) +
  geom_point(size = 3) +
  scale_color_manual(values = c(
    "Ferrari"  = "#DC0000",
    "McLaren"  = "#FF8700",
    "Mercedes" = "#00D2BE",
    "Red Bull" = "#0600EF"
  )) +
  labs(
    title    = "Son 5 Yılda Takımlar Arası Puan Savaşı (2020 - 2024)",
    subtitle = "pivot_longer() ile dönüştürülen uzun formattan üretilmiştir",
    x        = "Sezon",
    y        = "Toplam Puan",
    color    = "Takım"
  ) +
  theme_minimal()

print(p2_takim_trend)

# 4.5 Grafik 5 (ggplot2 - Çizgi + Düzleştirme / geom_smooth): 75 Yılda F1 dayanıklılık evrimi
p3_dayaniklilik <- f1_ana %>%
  group_by(yil, durum_grubu) %>%
  summarise(n = n(), .groups = "drop") %>%
  group_by(yil) %>%
  mutate(oran = n / sum(n) * 100) %>%
  filter(durum_grubu %in% c("Yarışı Tamamladı", "Mekanik Arıza", "Kaza / Temas")) %>%
  ggplot(aes(x = yil, y = oran, color = durum_grubu)) +
  geom_line(alpha = 0.4, linewidth = 0.8) +
  geom_smooth(se = FALSE, linewidth = 1.3) +
  labs(
    title    = "75 Yılda F1 Dayanıklılığının Evrimi (1950 - 2024)",
    subtitle = "Mekanik arızaların azalışı ve yarış tamamlama oranının yükselişi",
    x        = "Yıl",
    y        = "Yarışlardaki Pay (%)",
    color    = "Durum"
  ) +
  theme_minimal()

print(p3_dayaniklilik)

# 4.6 Grafik 6 (ggplot2 - Serpilme + facet_wrap): Başlangıç sırası vs Bitiş sırası (2020–2024)
p4_grid_sonuc <- f1_ana %>%
  filter(yil >= 2020, grid > 0, takim_adi %in% c("Red Bull", "Mercedes", "Ferrari", "McLaren")) %>%
  ggplot(aes(x = grid, y = positionOrder, color = takim_adi)) +
  geom_point(alpha = 0.45) +
  geom_smooth(method = "lm", se = FALSE, color = "black", linewidth = 0.9) +
  facet_wrap(~ takim_adi) +
  labs(
    title = "Başlangıç Sırası (Grid) ile Bitiş Sırası İlişkisi (2020-2024)",
    x     = "Başlangıç Sırası (Grid)",
    y     = "Bitiş Sırası (Position)",
    color = "Takım"
  ) +
  theme_minimal() +
  theme(legend.position = "none")

print(p4_grid_sonuc)

# 4.7 Korelasyon Matrisi (cor) ve Serpilme Matrisi (pairs)
cor_f1 <- cor(
  f1_ana[, c("grid", "positionOrder", "points", "laps", "fastestLapSpeed_num")],
  use = "complete.obs"
)
print(round(cor_f1, 3))

par(mar = c(2, 2, 2, 1))
pairs(
  f1_ana %>%
    filter(!is.na(fastestLapSpeed_num), grid > 0) %>%
    select(grid, positionOrder, points, fastestLapSpeed_num) %>%
    slice_head(n = 1500),
  main = "Sayısal Performans Değişkenleri Saçılım Matrisi"
)

# 4.8 Grafikleri sunum ve rapor için yüksek çözünürlüklü PNG olarak kaydetme
ggsave("f1_pilotlar.png",      plot = p1_pilotlar,     width = 9, height = 5, dpi = 300)
ggsave("f1_takim_trend.png",   plot = p2_takim_trend,  width = 9, height = 5, dpi = 300)
ggsave("f1_dayaniklilik.png",  plot = p3_dayaniklilik, width = 9, height = 5, dpi = 300)
ggsave("f1_grid_sonuc.png",    plot = p4_grid_sonuc,   width = 9, height = 6, dpi = 300)
                                                     





















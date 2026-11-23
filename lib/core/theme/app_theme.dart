import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  // ============================================================
  // 1. BAGIAN TIPOGRAFI / TEKS (Ukuran & Ketebalan Font Standar)
  // ============================================================
  static const TextTheme _textTheme = TextTheme(
    // Judul Utama Halaman (Contoh: Banner selamat datang / headline hero)
    displayLarge: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w800,
      color: AppColors.textPrimary,
      letterSpacing: -0.5,
    ),
    // Judul Section Besar (Contoh: "Katalog Inventaris Barang")
    headlineLarge: TextStyle(
      fontSize: 26,
      fontWeight: FontWeight.w800,
      color: AppColors.textPrimary,
      letterSpacing: -0.4,
    ),
    // Judul Section Sedang (Contoh: Sub-judul atau judul statistik dashboard)
    headlineMedium: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
      letterSpacing: -0.2,
    ),
    // Judul Kartu / Modal Dialog (Contoh: Nama barang di daftar kartu)
    titleLarge: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
    ),
    // Judul Item Kecil / Sub-item (Contoh: Label nama organisasi)
    titleMedium: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    ),
    // Teks Paragraf Utama / Bacaan (Teks isi deskripsi barang lengkap)
    bodyLarge: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w400,
      color: AppColors.textPrimary,
      height: 1.5,
    ),
    // Teks Sekunder / Keterangan Pendukung (Contoh: Nomor telepon, tanggal)
    bodyMedium: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: AppColors.textSecondary,
      height: 1.45,
    ),
    // Teks Kecil / Keterangan Tambahan / Placeholder (Contoh: "Maksimal 100 karakter")
    bodySmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: AppColors.textHint,
    ),
    // Teks di Dalam Tombol (Teks tebal pada tombol aksi)
    labelLarge: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      color: AppColors.textOnPrimary,
      letterSpacing: 0.1,
    ),
  );

  // ============================================================
  // 2. KONFIGURASI TEMA TERANG (LIGHT THEME) APLIKASI
  // ============================================================
  static ThemeData light = ThemeData(
    useMaterial3: true,
    fontFamily: 'Segoe UI',
    fontFamilyFallback: const ['Plus Jakarta Sans', 'Inter', 'Roboto', 'sans-serif'],
    brightness: Brightness.light,
    primaryColor: AppColors.primary,
    scaffoldBackgroundColor: AppColors.background,
    textTheme: _textTheme,
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.surface,
      error: AppColors.error,
      onPrimary: AppColors.textOnPrimary,
      onSurface: AppColors.textPrimary,
    ),

    // ------------------------------------------------------------
    // A. BAGIAN HEADER / APPBAR (Bilah Navigasi Bagian Atas)
    // ------------------------------------------------------------
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surface, // Warna background putih bersih
      foregroundColor: AppColors.textPrimary, // Warna teks & icon tombol back
      elevation: 0, // Tanpa bayangan (efek modern flat/bersih)
      centerTitle: false, // Judul rata kiri
      titleTextStyle: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    ),

    // ------------------------------------------------------------
    // B. BAGIAN INPUT FORM / TEXTFIELD (Kolom Isian Data / Formulir)
    // ------------------------------------------------------------
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface, // Background putih di dalam kolom
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      // Garis tepi default (bentuk kapsul / pill dengan radius 24px)
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      // Garis tepi saat input sedang diam / tidak diklik
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      // Garis tepi saat kolom sedang aktif diketik (berubah warna primer)
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      // Garis tepi saat input mengalami error / validasi gagal (berwarna merah)
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 14),
      labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
    ),

    // ------------------------------------------------------------
    // C. BAGIAN TOMBOL UTAMA / ELEVATED BUTTON (Tombol Aksi Kapsul)
    // ------------------------------------------------------------
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary, // Warna dasar tombol (oranye/biru primer)
        foregroundColor: AppColors.textOnPrimary, // Warna teks di dalam tombol (putih)
        elevation: 0, // Datar tanpa bayangan jatuh berlebih
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        // Sudut membulat penuh menyerupai kapsul (Pill button)
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
    ),

    // ------------------------------------------------------------
    // D. BAGIAN KARTU / CARD (Wadah Konten Barang & Statistik)
    // ------------------------------------------------------------
    cardTheme: CardThemeData(
      color: AppColors.surface, // Latar belakang kartu putih
      elevation: 0, // Tanpa bayangan mengambang
      // Sudut kartu membulat 18px dengan garis tepi tipis 1px
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border, width: 1),
      ),
    ),

    // ------------------------------------------------------------
    // E. BAGIAN PEMISAH / DIVIDER (Garis Pembatas Antar Menu/Item)
    // ------------------------------------------------------------
    dividerTheme: const DividerThemeData(
      color: AppColors.divider, // Warna garis abu-abu halus
      thickness: 1, // Ketebalan garis 1 pixel
      space: 1, // Ruang vertikal garis
    ),
  );
}

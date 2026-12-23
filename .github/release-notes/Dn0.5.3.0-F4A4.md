Improvement: the NSF export error for modules that don't fit the bank-switched fixed area now shows where the space went.

- When the instrument, sequence and DPCM data plus the driver do not fit in the fixed area ($3000 bytes, $8000-$AFFF) of a bank-switched NSF, the export stops with "can't fit within bank allocation". This version also prints the size of the driver, the size of NSFDRV, the size of the instrument/sequence/DPCM data, and by how many bytes the area is exceeded.
- Nothing else changes. Modules that exported before export the same way.

Downloads: Win32 and x64 builds (7z).

## 日本語

改善: バンク切り替えの NSF で、固定領域に収まらないときのエラーに、内訳を表示するようにしました。

- 音色、シーケンス、DPCM のデータとドライバが、固定領域($3000 バイト、$8000-$AFFF)に収まらないと、書き出しは「can't fit within bank allocation」で止まります。この版では、そのときに、ドライバのサイズ、NSFDRV のサイズ、音色・シーケンス・DPCM データのサイズ、超過したバイト数も表示します。
- それ以外は変わりません。これまで書き出せていた曲は、同じように書き出せます。

ダウンロード: Win32 版と x64 版(7z)

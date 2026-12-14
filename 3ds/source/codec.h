#pragma once
#include <stdint.h>

/* Level-5 XORShift save cipher (symmetric) + zlib CRC-32. See NOTES.md. */
void ie_xor_body(uint8_t *buf, uint32_t len);
uint32_t ie_crc32(const uint8_t *buf, uint32_t len);

/* decrypt just the u16 magic at offset 4, given the file's first 6 bytes
 * and the seed from its trailer — cheap save-type probe */
uint16_t ie_magic(const uint8_t *head6, uint32_t seed);

/* Galaxy stores the 8-byte trailer as the 3DS secure value and refuses a save
 * whose trailer differs, so an edited Galaxy save must keep it. buf: encrypted
 * with the original seed, trailer still the original crc + seed. Rewrites
 * ignored section tag bytes until crc32(buf[0, len-8)) equals the trailer's
 * crc again. Returns 0 on success, -1 if that is impossible (buf then holds
 * a body that does not match its trailer: do not write it). */
int galaxy_fix_checksum(uint8_t *buf, uint32_t len);

/* encrypt a decrypted save in place, trailer = its original crc + seed.
 * Galaxy (galaxy != 0) keeps the trailer and runs galaxy_fix_checksum,
 * the other games get a fresh crc. Returns 0, or -1 if the Galaxy fix fails. */
int ie_encode(uint8_t *buf, uint32_t len, int galaxy);

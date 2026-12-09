/*
** Dn-FamiTracker - NES/Famicom sound tracker
** Copyright (C) 2020-2025 D.P.C.M.
** FamiTracker Copyright (C) 2005-2020 Jonathan Liss
** 0CC-FamiTracker Copyright (C) 2014-2018 HertzDevil
**
** This program is free software: you can redistribute it and/or modify
** it under the terms of the GNU General Public License as published by
** the Free Software Foundation, either version 3 of the License, or
** (at your option) any later version.
**
** This program is distributed in the hope that it will be useful,
** but WITHOUT ANY WARRANTY; without even the implied warranty of
** MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
** GNU General Public License for more details.
**
** You should have received a copy of the GNU General Public License
** along with this program. If not, see https://www.gnu.org/licenses/.
*/

#pragma once

#include <cstdint>
#include <cstring>
#include <vector>

// NSFP container writer. Format:
//   file header block (256 bytes): "NSFP", version u16 (= 1), reserved u16, chunk count u32, reserved u32, zero fill
//   per chunk: header block (256 bytes): type[4], flags u32 (bit 0 = critical), payload size u32, CRC32 u32, zero fill
//              + the payload, zero-padded to a multiple of 256 bytes
//   all little-endian.
// Chunks written here: "NSF " (the NSF file) and "F4A " (the whole PVI file).
namespace Nsfp {

typedef std::vector<unsigned char> Bytes;

inline uint32_t Crc32(const unsigned char *p, size_t n)
{
	uint32_t c = 0xFFFFFFFFu;
	for (size_t i = 0; i < n; i++) {
		c ^= p[i];
		for (int k = 0; k < 8; k++)
			c = (c >> 1) ^ (0xEDB88320u & (0u - (c & 1u)));
	}
	return ~c;
}

inline void Put32(Bytes &b, uint32_t v) { for (int i = 0; i < 4; i++) b.push_back((v >> (8 * i)) & 255); }
inline void Pad(Bytes &b) { while (b.size() % 256) b.push_back(0); }

inline void AppendChunk(Bytes &out, const char Type[4], const Bytes &Payload)
{
	out.insert(out.end(), Type, Type + 4);
	Put32(out, 1);		// critical
	Put32(out, static_cast<uint32_t>(Payload.size()));
	Put32(out, Crc32(Payload.data(), Payload.size()));
	Pad(out);
	out.insert(out.end(), Payload.begin(), Payload.end());
	Pad(out);
}

// pPvi may be empty (no F4A chunk).
inline Bytes Build(const Bytes &Nsf, const Bytes &Pvi)
{
	Bytes out;
	const char Magic[4] = { 'N', 'S', 'F', 'P' };
	out.insert(out.end(), Magic, Magic + 4);
	out.push_back(1); out.push_back(0);		// version
	out.push_back(0); out.push_back(0);
	Put32(out, Pvi.empty() ? 1 : 2);
	Put32(out, 0);
	Pad(out);
	AppendChunk(out, "NSF ", Nsf);
	if (!Pvi.empty())
		AppendChunk(out, "F4A ", Pvi);
	return out;
}

}

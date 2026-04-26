local BufferUtils = {}

local VEC3_PRECISION = 10 
local BYTES_PER_NPC = 9 -- 2 UID+ 6 Vector3 + 1 health

--write
function BufferUtils.WriteUInt16(buf, offset, value)
	buffer.writeu16(buf, offset, value)
	return offset + 2
end

function BufferUtils.WriteUInt8(buf, offset, value)
	buffer.writeu8(buf, offset, value)
	return offset + 1
end

function BufferUtils.WriteVector3(buf, offset, vec3)
	buffer.writei16(buf, offset, math.round(vec3.X * VEC3_PRECISION))
	buffer.writei16(buf, offset + 2, math.round(vec3.Y * VEC3_PRECISION))
	buffer.writei16(buf, offset + 4, math.round(vec3.Z * VEC3_PRECISION))
	return offset + 6
end

function BufferUtils.PackUpdates(updates)
	local count = 0
	for _ in pairs(updates) do
		count += 1
	end

	if count == 0 then return nil end

	local buf = buffer.create(1 + count * BYTES_PER_NPC)

	buffer.writeu8(buf, 0, count)
	local offset = 1

	for uid, data in pairs(updates) do
		offset = BufferUtils.WriteUInt16(buf, offset, tonumber(uid))
		offset = BufferUtils.WriteVector3(buf, offset, data.Position)
		offset = BufferUtils.WriteUInt8(buf, offset, data.Health)
	end

	return buf
end

--read
function BufferUtils.ReadUInt16(buf, offset)
	return buffer.readu16(buf, offset), offset + 2
end

function BufferUtils.ReadUInt8(buf, offset)
	return buffer.readu8(buf, offset), offset + 1
end

function BufferUtils.ReadVector3(buf, offset)
	local x = buffer.readi16(buf, offset) / VEC3_PRECISION
	local y = buffer.readi16(buf, offset + 2) / VEC3_PRECISION
	local z = buffer.readi16(buf, offset + 4) / VEC3_PRECISION
	return Vector3.new(x, y, z), offset + 6
end

function BufferUtils.UnpackUpdates(buf)
	local updates = {}

	local count = buffer.readu8(buf, 0)
	local offset = 1

	for i = 1, count do
		local uid, position, health

		uid, offset = BufferUtils.ReadUInt16(buf, offset)
		position, offset = BufferUtils.ReadVector3(buf, offset)
		health, offset = BufferUtils.ReadUInt8(buf, offset)

		updates[uid] = {
			Position = position,
			Health = health
		}
	end

	return updates
end

return BufferUtils
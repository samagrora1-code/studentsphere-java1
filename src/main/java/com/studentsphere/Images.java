package com.studentsphere;

import java.io.*;
import java.util.*;
import javax.imageio.ImageIO;
import javax.imageio.ImageReader;
import javax.imageio.stream.ImageInputStream;

/** Checks and stores uploaded photos (JPEGs sent as data URLs by upload.js). */
public final class Images {
    private static final int MAX_BYTES = 500_000, MAX_SIDE = 2000, MAX_PHOTOS = 4;
    private static final String PREFIX = "data:image/jpeg;base64,";

    static { ImageIO.setUseCache(false); }

    private Images() {}

    private static IllegalArgumentException bad() {
        return new IllegalArgumentException("That photo could not be used. Choose a smaller JPG or PNG photo.");
    }

    public static List<byte[]> parseAll(String[] raws) { return parseAll(raws, MAX_PHOTOS); }

    /** Checks every submitted photo. Empty or missing values are skipped. */
    public static List<byte[]> parseAll(String[] raws, int max) {
        List<byte[]> out = new ArrayList<>();
        if (raws == null) return out;
        for (String r : raws) {
            if (r == null || r.trim().isEmpty()) continue;
            if (out.size() >= max) throw new IllegalArgumentException("You can add up to " + max + " photos here.");
            out.add(parse(r.trim()));
        }
        return out;
    }

    /** Next free position for the property photos of an owner. */
    public static int nextPos(String ownerType, long ownerId) {
        Object n = Db.query("SELECT COALESCE(MAX(pos), -1) + 1 AS n FROM photos WHERE owner_type = ? AND owner_id = ? AND room_id IS NULL",
                            ownerType, ownerId).get(0).get("n");
        return ((Number) n).intValue();
    }

    public static int nextRoomPos(long roomId) {
        Object n = Db.query("SELECT COALESCE(MAX(pos), -1) + 1 AS n FROM photos WHERE room_id = ?", roomId).get(0).get("n");
        return ((Number) n).intValue();
    }

    public static void save(String ownerType, long ownerId, List<byte[]> images) { save(ownerType, ownerId, images, 0); }

    public static void save(String ownerType, long ownerId, List<byte[]> images, int start) {
        for (int i = 0; i < images.size(); i++) {
            Db.update("INSERT INTO photos (owner_type, owner_id, pos, data) VALUES (?,?,?,?)",
                      ownerType, ownerId, start + i, images.get(i));
        }
    }

    /** Stores photos of one room option (shown only on that room's card). */
    public static void saveRoom(long stayId, long roomId, List<byte[]> images) { saveRoom(stayId, roomId, images, 0); }

    public static void saveRoom(long stayId, long roomId, List<byte[]> images, int start) {
        for (int i = 0; i < images.size(); i++) {
            Db.update("INSERT INTO photos (owner_type, owner_id, room_id, pos, data) VALUES ('stay', ?, ?, ?, ?)",
                      stayId, roomId, start + i, images.get(i));
        }
    }

    /** Returns the JPEG bytes, or throws IllegalArgumentException with a message for the user. */
    public static byte[] parse(String dataUrl) {
        if (!dataUrl.startsWith(PREFIX) || dataUrl.length() > MAX_BYTES * 4 / 3 + 100) throw bad();
        byte[] b;
        try { b = Base64.getDecoder().decode(dataUrl.substring(PREFIX.length())); }
        catch (IllegalArgumentException e) { throw bad(); }
        if (b.length < 4 || b.length > MAX_BYTES
            || (b[0] & 0xFF) != 0xFF || (b[1] & 0xFF) != 0xD8 || (b[2] & 0xFF) != 0xFF) throw bad();
        try (ImageInputStream in = ImageIO.createImageInputStream(new ByteArrayInputStream(b))) {
            if (in == null) throw bad();
            Iterator<ImageReader> readers = ImageIO.getImageReaders(in);
            if (!readers.hasNext()) throw bad();
            ImageReader r = readers.next();
            try {
                r.setInput(in);
                int w = r.getWidth(0), h = r.getHeight(0);
                if (w < 1 || h < 1 || w > MAX_SIDE || h > MAX_SIDE) throw bad();
            } finally {
                r.dispose();
            }
        } catch (IOException e) {
            throw bad();
        }
        return b;
    }
}

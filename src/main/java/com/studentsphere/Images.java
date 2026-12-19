package com.studentsphere;

import java.io.*;
import java.util.*;
import javax.imageio.ImageIO;
import javax.imageio.ImageReader;
import javax.imageio.stream.ImageInputStream;

/** Checks an uploaded photo (a JPEG sent as a data URL by upload.js). */
public final class Images {
    private static final int MAX_BYTES = 500_000, MAX_SIDE = 2000;
    private static final String PREFIX = "data:image/jpeg;base64,";

    static { ImageIO.setUseCache(false); }

    private Images() {}

    private static IllegalArgumentException bad() {
        return new IllegalArgumentException("That photo could not be used. Choose a smaller JPG or PNG photo.");
    }

    private static final int MAX_PHOTOS = 4;

    /** Checks every submitted photo (at most 4). Empty or missing values are skipped. */
    public static List<byte[]> parseAll(String[] raws) {
        List<byte[]> out = new ArrayList<>();
        if (raws == null) return out;
        for (String r : raws) {
            if (r == null || r.trim().isEmpty()) continue;
            if (out.size() >= MAX_PHOTOS) throw new IllegalArgumentException("You can add up to 4 photos.");
            out.add(parse(r.trim()));
        }
        return out;
    }

    /** Stores the photos for a listing, in order. */
    public static void save(String ownerType, long ownerId, List<byte[]> images) {
        for (int i = 0; i < images.size(); i++) {
            Db.update("INSERT INTO photos (owner_type, owner_id, pos, data) VALUES (?,?,?,?)",
                      ownerType, ownerId, i, images.get(i));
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

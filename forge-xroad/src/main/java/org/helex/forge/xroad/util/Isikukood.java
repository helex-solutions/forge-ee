package org.helex.forge.xroad.util;

import java.time.LocalDate;

/**
 * Estonian national personal-identification code (<i>isikukood</i>, EVS&nbsp;585). The 11 digits
 * encode century + sex (digit&nbsp;1), birth date (digits&nbsp;2–7), a serial (8–10) and a control
 * digit (11). Used by the practitioner registry services to derive {@code gender} and
 * {@code birthDate} when the registry does not return them separately.
 */
public final class Isikukood {

    public enum Sex {
        MALE,
        FEMALE
    }

    private Isikukood() {}

    /** Length, all-digits, valid century marker, real calendar date, and control-digit check. */
    public static boolean isValid(String code) {
        if (code == null || code.length() != 11) return false;
        for (int i = 0; i < 11; i++) {
            if (!Character.isDigit(code.charAt(i))) return false;
        }
        if (centuryBase(code.charAt(0) - '0') < 0) return false;
        return birthDateOrNull(code) != null && controlDigit(code) == (code.charAt(10) - '0');
    }

    /** @throws IllegalArgumentException if {@code code} is not a structurally valid isikukood */
    public static Sex sex(String code) {
        requireValid(code);
        int first = code.charAt(0) - '0';
        return (first % 2 == 1) ? Sex.MALE : Sex.FEMALE;
    }

    /** @throws IllegalArgumentException if {@code code} is not a structurally valid isikukood */
    public static LocalDate birthDate(String code) {
        requireValid(code);
        return birthDateOrNull(code);
    }

    private static void requireValid(String code) {
        if (!isValid(code)) {
            throw new IllegalArgumentException("Invalid Estonian personal code");
        }
    }

    private static LocalDate birthDateOrNull(String code) {
        int base = centuryBase(code.charAt(0) - '0');
        if (base < 0) return null;
        try {
            int year = base + Integer.parseInt(code.substring(1, 3));
            int month = Integer.parseInt(code.substring(3, 5));
            int day = Integer.parseInt(code.substring(5, 7));
            return LocalDate.of(year, month, day);
        } catch (RuntimeException e) {
            return null;
        }
    }

    /** Century base year from the first digit, or -1 if the digit is not a valid marker. */
    private static int centuryBase(int firstDigit) {
        return switch (firstDigit) {
            case 1, 2 -> 1800;
            case 3, 4 -> 1900;
            case 5, 6 -> 2000;
            case 7, 8 -> 2100;
            default -> -1;
        };
    }

    private static int controlDigit(String code) {
        int[] w1 = {1, 2, 3, 4, 5, 6, 7, 8, 9, 1};
        int[] w2 = {3, 4, 5, 6, 7, 8, 9, 1, 2, 3};
        int sum = 0;
        for (int i = 0; i < 10; i++) sum += (code.charAt(i) - '0') * w1[i];
        int mod = sum % 11;
        if (mod < 10) return mod;
        sum = 0;
        for (int i = 0; i < 10; i++) sum += (code.charAt(i) - '0') * w2[i];
        mod = sum % 11;
        return mod < 10 ? mod : 0;
    }
}

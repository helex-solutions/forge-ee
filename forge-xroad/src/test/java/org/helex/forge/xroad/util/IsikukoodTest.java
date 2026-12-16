package org.helex.forge.xroad.util;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.time.LocalDate;
import org.junit.jupiter.api.Test;

class IsikukoodTest {

    @Test
    void derivesSexAndBirthDateForMale1900s() {
        String code = "37605030299"; // 1900s, male, 1976-05-03
        assertThat(Isikukood.isValid(code)).isTrue();
        assertThat(Isikukood.sex(code)).isEqualTo(Isikukood.Sex.MALE);
        assertThat(Isikukood.birthDate(code)).isEqualTo(LocalDate.of(1976, 5, 3));
    }

    @Test
    void derivesSexAndBirthDateForFemale2000s() {
        String code = "60001019906"; // 2000s, female, 2000-01-01
        assertThat(Isikukood.isValid(code)).isTrue();
        assertThat(Isikukood.sex(code)).isEqualTo(Isikukood.Sex.FEMALE);
        assertThat(Isikukood.birthDate(code)).isEqualTo(LocalDate.of(2000, 1, 1));
    }

    @Test
    void rejectsBadChecksumWrongLengthAndNonDigits() {
        assertThat(Isikukood.isValid("37605030298")).isFalse(); // wrong control digit
        assertThat(Isikukood.isValid("3760503029")).isFalse(); // too short
        assertThat(Isikukood.isValid("3760503029X")).isFalse(); // non-digit
        assertThat(Isikukood.isValid(null)).isFalse();
    }

    @Test
    void rejectsImpossibleCalendarDate() {
        assertThat(Isikukood.isValid("37613030290")).isFalse(); // month 13
    }

    @Test
    void throwsOnInvalidForDerivation() {
        assertThatThrownBy(() -> Isikukood.sex("invalid")).isInstanceOf(IllegalArgumentException.class);
    }
}

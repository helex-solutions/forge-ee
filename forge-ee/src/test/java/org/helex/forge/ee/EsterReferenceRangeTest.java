package org.helex.forge.ee;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.List;
import org.helex.forge.datatype.Coding;
import org.helex.forge.datatype.ReferenceRange;
import org.helex.forge.datatype.ReferenceRangeParser;
import org.helex.forge.registry.ForgeCoreBootstrap;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;

/**
 * The qualitative branch of {@link ReferenceRangeParser} with the Ester vocabulary that {@link
 * EeBootstrap} registers — moved here from forge-core's {@code ReferenceRangeParserTest}, which
 * keeps every other branch.
 */
class EsterReferenceRangeTest {

    @BeforeAll
    static void bootstrap() {
        ForgeCoreBootstrap.init();
    }

    @Test
    void qualitativeMapsToSnomed() {
        List<ReferenceRange> out = ReferenceRangeParser.parse("neg", null);
        assertThat(out).hasSize(1);
        ReferenceRange rr = out.get(0);
        assertThat(rr.getKind()).isEqualTo(ReferenceRange.KIND_CODED);
        assertThat(rr.getCategory()).isEqualTo(ReferenceRange.CAT_REFERENCE);
        assertThat(rr.getConcepts()).hasSize(1);
        Coding c = rr.getConcepts().get(0);
        assertThat(c.getSystem()).isEqualTo("http://snomed.info/sct");
        assertThat(c.getCode()).isEqualTo("260385009");
        assertThat(c.getDisplay()).isEqualTo("neg");
    }

    @Test
    void unknownQualitativeFallsToLocalCodeSystem() {
        List<ReferenceRange> out = ReferenceRangeParser.parse("Positiivne (nõrgalt)", null);
        assertThat(out).hasSize(1);
        ReferenceRange rr = out.get(0);
        assertThat(rr.getKind()).isEqualTo(ReferenceRange.KIND_CODED);
        Coding c = rr.getConcepts().get(0);
        // letters-only, lowercased; not a known key -> local Ester code system
        assertThat(c.getSystem()).isEqualTo("https://ester.rh.ee/CodeSystem/qualitative-result");
        assertThat(c.getCode()).isEqualTo("positiivnenrgalt");
        assertThat(c.getDisplay()).isEqualTo("Positiivne (nõrgalt)");
    }
}

package org.helex.forge.cda.spi;

import org.helex.forge.cda.CdaNarrative;
import org.helex.forge.cda.CdaTypes;
import org.helex.forge.cda.v3.POCDMT000040Section;
import org.helex.forge.resource.Composition;

/**
 * Builds the national section for one national section code ({@code HOSP}, {@code DGN}, ...)
 * from the {@code Composition.section} that carries that code.
 *
 * <p>The section builder writes the section itself — code, title, narrative text and any entries
 * that come from the Composition rather than from a referenced resource. The entries of the
 * resources the section references ({@code Composition.section.entry}) are added after it by the
 * {@link CdaEntryBuilder}s registered for the code.
 */
public interface CdaSectionBuilder {

    /** The national section code this builder handles, e.g. {@code DGN}. */
    String sectionCode();

    POCDMT000040Section build(Composition.R5.Section section, CdaMappingContext context);

    /**
     * The common case: code, title and the narrative of the Composition section ({@code
     * text.div}, converted by {@link CdaNarrative#fromXhtml}); the title falls back to the
     * national display.
     *
     * @param codeSystem the national section list the code belongs to, e.g. {@code
     *     1.3.6.1.4.1.28284.6.2.2.11.2}
     */
    static CdaSectionBuilder text(String code, String codeSystem, String displayName) {
        return new CdaSectionBuilder() {
            @Override
            public String sectionCode() {
                return code;
            }

            @Override
            public POCDMT000040Section build(Composition.R5.Section source, CdaMappingContext context) {
                return newSection(code, codeSystem, displayName, source);
            }
        };
    }

    /** A {@code DOCSECT} section with the national code, title and the source's narrative. */
    static POCDMT000040Section newSection(
            String code, String codeSystem, String displayName, Composition.R5.Section source) {
        POCDMT000040Section section = new POCDMT000040Section();
        section.getClassCode().add("DOCSECT");
        section.getMoodCode().add("EVN");
        section.setCode(CdaTypes.ce(code, codeSystem, "Sektsiooni kodeering", displayName));
        String title = source.getTitle() != null ? source.getTitle() : displayName;
        section.setTitle(CdaTypes.st(title));
        if (source.getText() != null && source.getText().getDiv() != null) {
            section.setText(CdaNarrative.fromXhtml(source.getText().getDiv()));
        }
        return section;
    }
}

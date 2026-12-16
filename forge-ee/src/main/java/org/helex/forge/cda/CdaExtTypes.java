package org.helex.forge.cda;

import org.helex.forge.cda.ext.CD;
import org.helex.forge.cda.ext.CE;
import org.helex.forge.cda.ext.CS;
import org.helex.forge.cda.ext.II;
import org.helex.forge.cda.ext.PQ;

/**
 * The {@link CdaTypes} factories for the national extension namespace ({@code
 * urn:hl7-EE-DL-Ext:v1}). The extension schema includes the HL7 datatypes into its own namespace,
 * so {@code ext:encounter/ext:id} is an {@code ext} {@code II}, not a {@code v3} one — the same
 * shape in a different Java package.
 */
public final class CdaExtTypes {

    private CdaExtTypes() {}

    public static II ii(String root, String extension) {
        II ii = new II();
        ii.setRoot(root);
        ii.setExtension(extension);
        return ii;
    }

    public static CS cs(String code) {
        CS cs = new CS();
        cs.setCode(code);
        return cs;
    }

    public static CE ce(String code, String codeSystem, String codeSystemName, String displayName) {
        CE ce = new CE();
        fill(ce, code, codeSystem, codeSystemName, displayName);
        return ce;
    }

    public static CD cd(String code, String codeSystem, String codeSystemName, String displayName) {
        CD cd = new CD();
        fill(cd, code, codeSystem, codeSystemName, displayName);
        return cd;
    }

    private static void fill(CD target, String code, String codeSystem, String codeSystemName, String displayName) {
        target.setCode(code);
        target.setCodeSystem(codeSystem);
        target.setCodeSystemName(codeSystemName);
        target.setDisplayName(displayName);
    }

    /** A quantity without a unit, e.g. the bed-day count ({@code ext:lengthOfStayQuantity}). */
    public static PQ pq(int value) {
        PQ pq = new PQ();
        pq.setValue(Integer.toString(value));
        return pq;
    }
}

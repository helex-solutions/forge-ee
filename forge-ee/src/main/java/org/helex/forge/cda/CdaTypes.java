package org.helex.forge.cda;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import org.helex.forge.cda.v3.CD;
import org.helex.forge.cda.v3.CE;
import org.helex.forge.cda.v3.CS;
import org.helex.forge.cda.v3.ED;
import org.helex.forge.cda.v3.II;
import org.helex.forge.cda.v3.INT;
import org.helex.forge.cda.v3.IVLTS;
import org.helex.forge.cda.v3.IVXBTS;
import org.helex.forge.cda.v3.ObjectFactory;
import org.helex.forge.cda.v3.PQ;
import org.helex.forge.cda.v3.ST;
import org.helex.forge.cda.v3.TS;

/**
 * Factories for the HL7 v3 datatypes ({@code urn:hl7-org:v3}) a mapper writes most. The generated
 * classes are plain JAXB beans; these only save the set-set-set and get the shapes right (text
 * content of {@code ST} / {@code ED}, the {@code low} / {@code high} elements of {@code IVL_TS}).
 *
 * <p>The national extension has its own copies of these types in its own namespace — see
 * {@link CdaExtTypes}.
 */
public final class CdaTypes {

    /** {@code YYYYMMDDHHMMSS}: the national documents carry times to the second, without an offset. */
    public static final DateTimeFormatter TIMESTAMP = DateTimeFormatter.ofPattern("yyyyMMddHHmmss");

    /** {@code YYYYMMDD}. */
    public static final DateTimeFormatter DATE = DateTimeFormatter.BASIC_ISO_DATE;

    private static final ObjectFactory V3 = new ObjectFactory();

    private CdaTypes() {}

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

    /** A string ({@code ST}): the text is the element's content. */
    public static ST st(String text) {
        ST st = new ST();
        st.getContent().add(text);
        return st;
    }

    /** Encapsulated data ({@code ED}) holding plain text, e.g. {@code originalText}. */
    public static ED ed(String text) {
        ED ed = new ED();
        ed.getContent().add(text);
        return ed;
    }

    public static TS ts(String value) {
        TS ts = new TS();
        ts.setValue(value);
        return ts;
    }

    /** A timestamp to the second, as wall-clock time in {@code zone}. */
    public static TS ts(OffsetDateTime value, ZoneId zone) {
        return ts(timestamp(value, zone));
    }

    public static TS ts(LocalDate value) {
        return ts(value.format(DATE));
    }

    /** {@code YYYYMMDDHHMMSS} of {@code value} as wall-clock time in {@code zone}. */
    public static String timestamp(OffsetDateTime value, ZoneId zone) {
        return value.atZoneSameInstant(zone).format(TIMESTAMP);
    }

    /** An interval of time; a {@code null} bound is left out. */
    public static IVLTS ivlTs(String low, String high) {
        IVLTS ivl = new IVLTS();
        if (low != null) {
            IVXBTS l = new IVXBTS();
            l.setValue(low);
            ivl.getRest().add(V3.createIVLTSLow(l));
        }
        if (high != null) {
            IVXBTS h = new IVXBTS();
            h.setValue(high);
            ivl.getRest().add(V3.createIVLTSHigh(h));
        }
        return ivl;
    }

    public static INT intValue(int value) {
        INT i = new INT();
        i.setValue(BigDecimal.valueOf(value).toBigInteger());
        return i;
    }

    public static PQ pq(BigDecimal value, String unit) {
        PQ pq = new PQ();
        pq.setValue(value.toPlainString());
        pq.setUnit(unit);
        return pq;
    }
}

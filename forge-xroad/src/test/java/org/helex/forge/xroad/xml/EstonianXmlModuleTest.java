package org.helex.forge.xroad.xml;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;
import org.junit.jupiter.api.Test;
import tools.jackson.dataformat.xml.annotation.JacksonXmlProperty;

class EstonianXmlModuleTest {

    record Holder(@JacksonXmlProperty(localName = "alates") LocalDate alates) {}

    @Test
    void emptyDateDeserialisesToNull() throws Exception {
        Holder h = XRoadXml.mapper().readValue("<Holder><alates>0000-00-00</alates></Holder>", Holder.class);
        assertThat(h.alates()).isNull();
    }

    @Test
    void blankDateDeserialisesToNull() throws Exception {
        Holder h = XRoadXml.mapper().readValue("<Holder><alates></alates></Holder>", Holder.class);
        assertThat(h.alates()).isNull();
    }

    @Test
    void isoDateDeserialises() throws Exception {
        Holder h = XRoadXml.mapper().readValue("<Holder><alates>2009-08-14</alates></Holder>", Holder.class);
        assertThat(h.alates()).isEqualTo(LocalDate.of(2009, 8, 14));
    }

    @Test
    void dateWithTimeSuffixIsTruncated() throws Exception {
        Holder h = XRoadXml.mapper().readValue("<Holder><alates>2009-08-14T00:00:00</alates></Holder>", Holder.class);
        assertThat(h.alates()).isEqualTo(LocalDate.of(2009, 8, 14));
    }
}

package org.helex.forge.xroad.soap;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import org.helex.forge.xroad.XRoadClientId;
import org.helex.forge.xroad.XRoadException;
import org.helex.forge.xroad.XRoadServiceId;
import org.junit.jupiter.api.Test;

class SoapEnvelopeTest {

    private static final XRoadClientId CLIENT = new XRoadClientId("EE", "COM", "12345678", "emr");
    private static final XRoadServiceId SERVICE =
            new XRoadServiceId("EE", "GOV", "70008799", "tam", "tvi02detail", "v1");

    @Test
    void buildsRequestWithXRoadHeadersAndBody() {
        String body = "<tvi02detail xmlns=\"http://tam.x-road.eu/\"><kood/></tvi02detail>";
        String env = SoapEnvelope.buildRequest(CLIENT, SERVICE, "EE/PIN/1234", "msg-1", body);

        assertThat(env)
                .contains("<id:serviceCode>tvi02detail</id:serviceCode>")
                .contains("<id:serviceVersion>v1</id:serviceVersion>")
                .contains("<id:subsystemCode>tam</id:subsystemCode>")
                .contains("<xrd:client id:objectType=\"SUBSYSTEM\">")
                .contains("<xrd:service id:objectType=\"SERVICE\">")
                .contains("<xrd:id>msg-1</xrd:id>")
                .contains("<xrd:userId>EE/PIN/1234</xrd:userId>")
                .contains("<xrd:protocolVersion>4.0</xrd:protocolVersion>")
                .contains(body);
    }

    @Test
    void omitsServiceVersionWhenAbsent() {
        XRoadServiceId noVer = new XRoadServiceId("EE", "GOV", "70008799", "tam", "registriisik", null);
        String env = SoapEnvelope.buildRequest(CLIENT, noVer, "u", "id", "<x/>");
        assertThat(env).doesNotContain("serviceVersion");
    }

    @Test
    void extractsResponseBodyChild() {
        String resp = "<soapenv:Envelope xmlns:soapenv=\"http://schemas.xmlsoap.org/soap/envelope/\">"
                + "<soapenv:Body><tvi02detailResponse xmlns=\"http://tam.x-road.eu/\">"
                + "<tulemus><veakood>0</veakood></tulemus></tvi02detailResponse></soapenv:Body></soapenv:Envelope>";
        String child = SoapEnvelope.extractBodyChild(resp);
        assertThat(child).contains("tvi02detailResponse").contains("veakood");
    }

    @Test
    void throwsOnSoapFault() {
        String fault = "<soapenv:Envelope xmlns:soapenv=\"http://schemas.xmlsoap.org/soap/envelope/\">"
                + "<soapenv:Body><soapenv:Fault><faultcode>Client</faultcode>"
                + "<faultstring>bad request</faultstring></soapenv:Fault></soapenv:Body></soapenv:Envelope>";
        assertThatThrownBy(() -> SoapEnvelope.extractBodyChild(fault))
                .isInstanceOf(XRoadException.class)
                .hasMessageContaining("bad request");
    }
}

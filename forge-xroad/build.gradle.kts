dependencies {
    // X-Road message binding: hand-authored / generated wire records bind to
    // the SOAP body via jackson-dataformat-xml (records, immutable). No Spring,
    // no SOAP framework — the SOAP transport (XRoadClient) is plain JDK
    // HttpClient + DOM.
    api(libs.jackson.dataformat.xml)

    // The REST transport (XRoadRestClient) sends through Apache HttpClient 5: the JDK client
    // writes every non-ASCII header character as '?', and X-Road carries free text in headers
    // (the request reason in X-Road-Issue). `implementation`, not `api`: a caller that hands
    // XRoadRestClient a client of its own declares httpclient5 itself.
    implementation(libs.httpclient5)
}

package org.helex.forge.cda;

import jakarta.xml.bind.JAXBElement;
import java.io.IOException;
import java.io.Serializable;
import java.io.StringReader;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import javax.xml.XMLConstants;
import javax.xml.namespace.QName;
import javax.xml.parsers.DocumentBuilderFactory;
import javax.xml.parsers.ParserConfigurationException;
import org.helex.forge.cda.v3.StrucDocBr;
import org.helex.forge.cda.v3.StrucDocCaption;
import org.helex.forge.cda.v3.StrucDocContent;
import org.helex.forge.cda.v3.StrucDocItem;
import org.helex.forge.cda.v3.StrucDocList;
import org.helex.forge.cda.v3.StrucDocParagraph;
import org.helex.forge.cda.v3.StrucDocSub;
import org.helex.forge.cda.v3.StrucDocSup;
import org.helex.forge.cda.v3.StrucDocTable;
import org.helex.forge.cda.v3.StrucDocTbody;
import org.helex.forge.cda.v3.StrucDocTd;
import org.helex.forge.cda.v3.StrucDocText;
import org.helex.forge.cda.v3.StrucDocTh;
import org.helex.forge.cda.v3.StrucDocThead;
import org.helex.forge.cda.v3.StrucDocTr;
import org.w3c.dom.Element;
import org.w3c.dom.Node;
import org.xml.sax.InputSource;
import org.xml.sax.SAXException;

/**
 * Section text: the CDA narrative block ({@code StrucDoc.Text}) from plain paragraphs or from the
 * XHTML {@code div} of a FHIR {@code Narrative}.
 *
 * <p>The two vocabularies are close but not the same, so the XHTML is carried over by structure:
 * {@code p} and headings become {@code paragraph}; {@code ul} / {@code ol} / {@code li} become
 * {@code list} / {@code item}; {@code table} keeps its rows and cells; {@code b} / {@code strong},
 * {@code i} / {@code em} and {@code u} become {@code content} with the {@code Bold} / {@code
 * Italics} / {@code Underline} style; {@code br}, {@code sub} and {@code sup} map one to one.
 * Other elements ({@code div}, {@code span}, {@code a}, ...) are transparent: their content is
 * kept, the element is not. A block the target position cannot hold (a list inside a table
 * header cell) is flattened to its content, so the text always survives and the result is always
 * schema-valid. Text is kept as written.
 */
public final class CdaNarrative {

    private static final String XHTML = "http://www.w3.org/1999/xhtml";

    private static final Set<String> BLOCKS_IN_TEXT = Set.of("paragraph", "list", "table");
    private static final Set<String> BLOCKS_IN_CELL = Set.of("paragraph", "list");

    private CdaNarrative() {}

    /** One {@code paragraph} per text, in order. */
    public static StrucDocText paragraphs(String... texts) {
        StrucDocText text = new StrucDocText();
        for (String t : texts) {
            StrucDocParagraph p = new StrucDocParagraph();
            p.getContent().add(t);
            text.getContent().add(element("paragraph", StrucDocParagraph.class, StrucDocText.class, p));
        }
        return text;
    }

    /**
     * The narrative block for an XHTML fragment (a FHIR {@code Narrative.div}).
     *
     * @throws IllegalArgumentException when the fragment is not well-formed XML
     */
    public static StrucDocText fromXhtml(String div) {
        Element root = parse(div);
        StrucDocText text = new StrucDocText();
        appendChildren(root, text.getContent(), StrucDocText.class, BLOCKS_IN_TEXT);
        return text;
    }

    private static void appendChildren(Element from, List<Serializable> to, Class<?> scope, Set<String> blocks) {
        for (Node n = from.getFirstChild(); n != null; n = n.getNextSibling()) {
            switch (n.getNodeType()) {
                case Node.TEXT_NODE, Node.CDATA_SECTION_NODE -> to.add(n.getNodeValue());
                case Node.ELEMENT_NODE -> append((Element) n, to, scope, blocks);
                default -> {}
            }
        }
    }

    private static void append(Element el, List<Serializable> to, Class<?> scope, Set<String> blocks) {
        String name = el.getLocalName().toLowerCase(Locale.ROOT);
        switch (name) {
            case "p", "h1", "h2", "h3", "h4", "h5", "h6" -> {
                if (!blocks.contains("paragraph")) {
                    appendChildren(el, to, scope, blocks);
                    return;
                }
                StrucDocParagraph p = new StrucDocParagraph();
                appendChildren(el, p.getContent(), StrucDocParagraph.class, Set.of());
                to.add(element("paragraph", StrucDocParagraph.class, scope, p));
            }
            case "ul", "ol" -> {
                if (!blocks.contains("list")) {
                    appendChildren(el, to, scope, blocks);
                    return;
                }
                StrucDocList list = new StrucDocList();
                list.setListType("ol".equals(name) ? "ordered" : "unordered");
                for (Element li : childElements(el)) {
                    StrucDocItem item = new StrucDocItem();
                    appendChildren(li, item.getContent(), StrucDocItem.class, BLOCKS_IN_TEXT);
                    list.getItem().add(item);
                }
                to.add(element("list", StrucDocList.class, scope, list));
            }
            case "table" -> {
                if (!blocks.contains("table")) {
                    appendChildren(el, to, scope, blocks);
                    return;
                }
                to.add(element("table", StrucDocTable.class, scope, table(el)));
            }
            case "br" -> to.add(element("br", StrucDocBr.class, scope, new StrucDocBr()));
            case "sub" -> {
                StrucDocSub sub = new StrucDocSub();
                sub.setContent(el.getTextContent());
                to.add(element("sub", StrucDocSub.class, scope, sub));
            }
            case "sup" -> {
                StrucDocSup sup = new StrucDocSup();
                sup.setContent(el.getTextContent());
                to.add(element("sup", StrucDocSup.class, scope, sup));
            }
            case "b", "strong", "i", "em", "u" -> {
                StrucDocContent content = new StrucDocContent();
                content.getStyleCode()
                        .add(
                                switch (name) {
                                    case "b", "strong" -> "Bold";
                                    case "u" -> "Underline";
                                    default -> "Italics";
                                });
                appendChildren(el, content.getContent(), StrucDocContent.class, Set.of());
                to.add(element("content", StrucDocContent.class, scope, content));
            }
            default -> appendChildren(el, to, scope, blocks);
        }
    }

    private static StrucDocTable table(Element el) {
        StrucDocTable table = new StrucDocTable();
        StrucDocTbody body = null;
        for (Element child : childElements(el)) {
            switch (child.getLocalName().toLowerCase(Locale.ROOT)) {
                case "caption" -> {
                    StrucDocCaption caption = new StrucDocCaption();
                    caption.getContent().add(child.getTextContent());
                    table.setCaption(caption);
                }
                case "thead" -> {
                    StrucDocThead head = new StrucDocThead();
                    childElements(child).forEach(tr -> head.getTr().add(row(tr)));
                    table.setThead(head);
                }
                case "tbody", "tfoot" -> {
                    StrucDocTbody tbody = new StrucDocTbody();
                    childElements(child).forEach(tr -> tbody.getTr().add(row(tr)));
                    table.getTbody().add(tbody);
                }
                case "tr" -> {
                    if (body == null) {
                        body = new StrucDocTbody();
                        table.getTbody().add(body);
                    }
                    body.getTr().add(row(child));
                }
                default -> {}
            }
        }
        return table;
    }

    private static StrucDocTr row(Element tr) {
        StrucDocTr row = new StrucDocTr();
        for (Element cell : childElements(tr)) {
            if ("th".equalsIgnoreCase(cell.getLocalName())) {
                StrucDocTh th = new StrucDocTh();
                appendChildren(cell, th.getContent(), StrucDocTh.class, Set.of());
                row.getThOrTd().add(th);
            } else {
                StrucDocTd td = new StrucDocTd();
                appendChildren(cell, td.getContent(), StrucDocTd.class, BLOCKS_IN_CELL);
                row.getThOrTd().add(td);
            }
        }
        return row;
    }

    private static List<Element> childElements(Element el) {
        List<Element> out = new ArrayList<>();
        for (Node n = el.getFirstChild(); n != null; n = n.getNextSibling()) {
            if (n instanceof Element e) {
                out.add(e);
            }
        }
        return out;
    }

    /** A narrative element in the position {@code scope} declares it. */
    private static <T> JAXBElement<T> element(String name, Class<T> type, Class<?> scope, T value) {
        return new JAXBElement<>(new QName(CdaXml.V3_NAMESPACE, name), type, scope, value);
    }

    private static Element parse(String div) {
        try {
            DocumentBuilderFactory f = DocumentBuilderFactory.newInstance();
            f.setNamespaceAware(true);
            f.setFeature(XMLConstants.FEATURE_SECURE_PROCESSING, true);
            f.setFeature("http://apache.org/xml/features/disallow-doctype-decl", true);
            // A bare fragment ("<p>…</p>", or plain text) is wrapped so it parses as one element.
            String xml = div.stripLeading().startsWith("<div") ? div : "<div xmlns=\"" + XHTML + "\">" + div + "</div>";
            return f.newDocumentBuilder()
                    .parse(new InputSource(new StringReader(xml)))
                    .getDocumentElement();
        } catch (ParserConfigurationException | SAXException | IOException ex) {
            throw new IllegalArgumentException("the narrative is not well-formed XHTML", ex);
        }
    }
}

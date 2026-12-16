package org.helex.forge.cda.spi;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Optional;
import org.helex.forge.cda.CdaTemplate;
import org.helex.forge.cda.CdaTypes;
import org.helex.forge.cda.v3.POCDMT000040ClinicalDocument;
import org.helex.forge.cda.v3.POCDMT000040Component2;
import org.helex.forge.cda.v3.POCDMT000040Component3;
import org.helex.forge.cda.v3.POCDMT000040Entry;
import org.helex.forge.cda.v3.POCDMT000040InfrastructureRootTypeId;
import org.helex.forge.cda.v3.POCDMT000040Section;
import org.helex.forge.cda.v3.POCDMT000040StructuredBody;
import org.helex.forge.datatype.CodeableConcept;
import org.helex.forge.datatype.Coding;
import org.helex.forge.datatype.Reference;
import org.helex.forge.jackson.ForgeMapper;
import org.helex.forge.resource.Bundle;
import org.helex.forge.resource.Composition;
import org.helex.forge.resource.OperationOutcome;
import org.helex.forge.resource.Resource;

/**
 * A {@link CdaDocumentMapper} assembled from builders: the document skeleton of the {@link
 * CdaTemplate} ({@code typeId}, {@code templateId}, {@code code}, {@code title}), then the {@link
 * CdaHeaderBuilder}, then one {@code structuredBody} section per {@code Composition.section}, in
 * the Composition's order:
 *
 * <ol>
 *   <li>the section's national code is the first {@code section.code} coding whose code has a
 *       registered {@link CdaSectionBuilder} — a section with none fails the mapping (a section is
 *       never dropped silently);
 *   <li>that builder writes the section;
 *   <li>each {@code section.entry} is resolved in the Bundle and handed to the {@link
 *       CdaEntryBuilder} registered for the section code and the resource's type. A reference
 *       that resolves to an {@code OperationOutcome} is a suppressed entry (the section keeps its
 *       text, the entry is left out, a warning is recorded); one that resolves to nothing, or to a
 *       type nobody maps, fails the mapping.
 * </ol>
 */
public final class TemplateDocumentMapper implements CdaDocumentMapper {

    /** {@code typeId/@root}: HL7 registered models. */
    public static final String TYPE_ID_ROOT = "2.16.840.1.113883.1.3";

    /** {@code typeId/@extension}: the CDA R2 hierarchical description. */
    public static final String TYPE_ID_EXTENSION = "POCD_HD000040";

    private static final String BODY = "/ClinicalDocument/component/structuredBody";

    private final CdaTemplate template;
    private final CdaHeaderBuilder header;
    private final Map<String, CdaSectionBuilder> sections;
    private final List<CdaEntryBuilder<?>> entries;

    private TemplateDocumentMapper(Builder b) {
        this.template = b.template;
        this.header = Objects.requireNonNull(b.header, "a header builder is required");
        this.sections = Map.copyOf(b.sections);
        this.entries = List.copyOf(b.entries);
    }

    public static Builder builder(CdaTemplate template) {
        return new Builder(template);
    }

    @Override
    public CdaTemplate template() {
        return template;
    }

    @Override
    public CdaMappingResult map(Bundle.R5 bundle) {
        CdaMappingContext context = CdaMappingContext.of(bundle, template);
        Composition.R5 composition = context.composition();

        POCDMT000040ClinicalDocument document = skeleton(template);
        header.build(composition, document, context);

        POCDMT000040StructuredBody body = new POCDMT000040StructuredBody();
        int index = 0;
        for (Composition.R5.Section source : orEmpty(composition.getSection())) {
            String code = sectionCode(source)
                    .orElseThrow(() -> new CdaMappingException("section \"" + source.getTitle()
                            + "\" has no national section code that template " + template.templateId() + " maps"));
            POCDMT000040Section section = sections.get(code).build(source, context);
            for (Reference reference : orEmpty(source.getEntry())) {
                addEntries(section, code, reference, context);
            }
            POCDMT000040Component3 component = new POCDMT000040Component3();
            component.setSection(section);
            body.getComponent().add(component);
            context.trace(BODY + "/component[" + ++index + "]/section", code);
        }
        POCDMT000040Component2 component = new POCDMT000040Component2();
        component.setStructuredBody(body);
        document.setComponent(component);
        return context.result(document);
    }

    /** The parts every document of the template starts with. */
    static POCDMT000040ClinicalDocument skeleton(CdaTemplate template) {
        POCDMT000040ClinicalDocument document = new POCDMT000040ClinicalDocument();
        POCDMT000040InfrastructureRootTypeId typeId = new POCDMT000040InfrastructureRootTypeId();
        typeId.setRoot(TYPE_ID_ROOT);
        typeId.setExtension(TYPE_ID_EXTENSION);
        document.setTypeId(typeId);
        document.getTemplateId().add(template.toTemplateId());
        document.setCode(CdaTypes.ce(
                template.documentTypeCode(), template.documentTypeCodeSystem(), "Dokumendi tüüp", template.title()));
        document.setTitle(CdaTypes.st(template.title()));
        return document;
    }

    private Optional<String> sectionCode(Composition.R5.Section source) {
        CodeableConcept code = source.getCode();
        if (code == null || code.getCoding() == null) {
            return Optional.empty();
        }
        return code.getCoding().stream()
                .map(Coding::getCode)
                .filter(Objects::nonNull)
                .filter(sections::containsKey)
                .findFirst();
    }

    private void addEntries(POCDMT000040Section section, String code, Reference reference, CdaMappingContext context) {
        Resource resource = context.resolve(reference)
                .orElseThrow(() ->
                        new CdaMappingException(code, "entry " + reference.getReference() + " is not in the Bundle"));
        if (resource instanceof OperationOutcome) {
            context.warn(code + ": entry " + reference.getReference() + " is suppressed; the section keeps its text");
            return;
        }
        CdaEntryBuilder<?> builder = entries.stream()
                .filter(e -> e.sectionCodes().contains(code) && e.resourceType().isInstance(resource))
                .findFirst()
                .orElseThrow(() ->
                        new CdaMappingException(code, "no entry builder for " + ForgeMapper.resourceTypeOf(resource)));
        section.getEntry().addAll(build(builder, resource, code, context));
    }

    private static <R extends Resource> List<POCDMT000040Entry> build(
            CdaEntryBuilder<R> builder, Resource resource, String code, CdaMappingContext context) {
        return builder.build(builder.resourceType().cast(resource), code, context);
    }

    private static <T> List<T> orEmpty(List<T> list) {
        return list == null ? List.of() : list;
    }

    /** Collects the builders; one section builder per section code. */
    public static final class Builder {
        private final CdaTemplate template;
        private CdaHeaderBuilder header;
        private final Map<String, CdaSectionBuilder> sections = new LinkedHashMap<>();
        private final List<CdaEntryBuilder<?>> entries = new ArrayList<>();

        private Builder(CdaTemplate template) {
            this.template = Objects.requireNonNull(template, "template");
        }

        public Builder header(CdaHeaderBuilder header) {
            this.header = header;
            return this;
        }

        public Builder section(CdaSectionBuilder section) {
            if (sections.putIfAbsent(section.sectionCode(), section) != null) {
                throw new IllegalArgumentException("two section builders for " + section.sectionCode());
            }
            return this;
        }

        public Builder entry(CdaEntryBuilder<?> entry) {
            entries.add(entry);
            return this;
        }

        public TemplateDocumentMapper build() {
            return new TemplateDocumentMapper(this);
        }
    }
}

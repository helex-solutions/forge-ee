package org.helex.forge.exchange;

import java.time.OffsetDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Objects;
import java.util.Optional;
import org.helex.forge.datatype.CodeableConcept;
import org.helex.forge.datatype.Coding;
import org.helex.forge.datatype.Extension;
import org.helex.forge.datatype.Identifier;
import org.helex.forge.datatype.Reference;
import org.helex.forge.resource.Bundle;
import org.helex.forge.resource.MessageHeader;
import org.helex.forge.resource.OperationOutcome;
import org.helex.forge.resource.Parameters;
import org.helex.forge.resource.Resource;

/**
 * The FHIR message every ixe ledger request and outcome is (IXE.17 § The message): a {@code Bundle}
 * of type {@code message} whose first entry is a {@link MessageHeader}, followed by Forge objects —
 * FHIR resources or {@link ExchangeResource} models — and, on an outcome, an {@link
 * OperationOutcome}.
 *
 * <p>A producer composes its Forge objects and calls {@link #request}; ixe reads one with {@link
 * #read} and answers with {@link #outcome}; a consumer reads the outcome with {@link #readOutcome}.
 * Nothing here is a map.
 */
public final class IxeMessage {

    public static final String EVENT_SYSTEM = "https://helex.org/fhir/CodeSystem/ixe-exchange-event";
    public static final String OPERATION_SYSTEM = "https://helex.org/fhir/CodeSystem/ixe-exchange-operation";
    public static final String KEY_SYSTEM = "urn:helex:ixe:idempotency-key";
    public static final String USER_SYSTEM = "urn:helex:user";
    public static final String TENANT_SYSTEM = "urn:helex:tenant";
    public static final String REASON_SYSTEM = "urn:helex:ixe:reason";
    public static final String DEFINITION_BASE = "https://forge.helex.org/events/ixe/";

    private static final String EXT = "https://helex.org/fhir/StructureDefinition/";
    public static final String EXT_SUBJECT = EXT + "ixe-subject";
    public static final String EXT_SUBJECT_VERSION = EXT + "ixe-subject-version";
    public static final String EXT_WITHHELD_REASON = EXT + "ixe-withheld-reason";
    public static final String EXT_LEDGER_STATUS = EXT + "ixe-ledger-status";
    public static final String EXT_REQUEST_ID = EXT + "ixe-request-id";
    public static final String EXT_CURRENT = EXT + "ixe-current";
    /**
     * On a {@code Parameters.parameter} {@link #parameters} wrote from a list element: {@code valueBoolean
     * true}. {@link #map} reads every parameter carrying it into a list, so a one-element list comes back as a
     * list, not as its single value. An empty list writes no parameter (FHIR has no valueless parameter) and so
     * comes back absent.
     */
    public static final String EXT_LIST = EXT + "ixe-list";

    /** The tag of the before-image of an update, where a message carries two of one resource. */
    public static final String TAG_SYSTEM = "https://helex.org/fhir/CodeSystem/ixe-message-entry";

    private IxeMessage() {}

    /** Whether {@code bundle} is a message rather than any other Bundle. */
    public static boolean isMessage(Bundle.R5 bundle) {
        return bundle != null && "message".equals(bundle.getType()) && header(bundle) != null;
    }

    // ---------------------------------------------------------------------------------- requests

    /** Start a request message of exchange type {@code event} and {@code operation}. */
    public static RequestBuilder request(String event, String operation) {
        return new RequestBuilder(event, operation);
    }

    /** Builds a request message. */
    public static final class RequestBuilder {
        private final String event;
        private final String operation;
        private String key;
        private String subject;
        private Integer version;
        private String author;
        private String tenant;
        private String reasonText;
        private String withheldReason;
        private final List<Reference> focus = new ArrayList<>();
        private final List<Resource> entries = new ArrayList<>();

        private RequestBuilder(String event, String operation) {
            this.event = Objects.requireNonNull(event, "event");
            this.operation = Objects.requireNonNull(operation, "operation");
        }

        /** The idempotency key, derived from state by the producer. */
        public RequestBuilder key(String idempotencyKey) {
            this.key = idempotencyKey;
            return this;
        }

        /** The per-subject FIFO key of the ledger (IXE.17 § Sequencing). */
        public RequestBuilder subject(String subject) {
            this.subject = subject;
            return this;
        }

        /** The producer's version the request stands for; opaque to the ledger. */
        public RequestBuilder subjectVersion(Integer version) {
            this.version = version;
            return this;
        }

        /** The acting user, by platform id only. */
        public RequestBuilder author(String platformUserId) {
            this.author = platformUserId;
            return this;
        }

        public RequestBuilder tenant(String tenant) {
            this.tenant = tenant;
            return this;
        }

        /** The request reason (e.g. the X-Road issue), as {@code MessageHeader.reason.text}. */
        public RequestBuilder reasonText(String text) {
            this.reasonText = text;
            return this;
        }

        /** A resource the message is about; fills the ledger's reference index. */
        public RequestBuilder focus(String reference) {
            if (reference != null && !reference.isBlank()) {
                focus.add(new Reference().setReference(reference));
            }
            return this;
        }

        /** A payload entry: a FHIR resource or an {@link ExchangeResource}. */
        public RequestBuilder entry(Resource resource) {
            if (resource != null) {
                entries.add(resource);
            }
            return this;
        }

        /** A payload entry tagged {@code tag} (e.g. {@code before}). */
        public RequestBuilder entry(Resource resource, String tag) {
            if (resource != null) {
                if (resource.getMeta() == null) {
                    resource.setMeta(new org.helex.forge.datatype.Meta());
                }
                List<Coding> tags = resource.getMeta().getTag() == null
                        ? new ArrayList<>()
                        : new ArrayList<>(resource.getMeta().getTag());
                tags.add(new Coding().setSystem(TAG_SYSTEM).setCode(tag));
                resource.getMeta().setTag(tags);
                entries.add(resource);
            }
            return this;
        }

        /** Mark the message as a change the producer withheld, with its reason word. */
        public RequestBuilder withheld(String reason) {
            this.withheldReason = reason;
            return this;
        }

        public Bundle.R5 build() {
            MessageHeader.R5 header = new MessageHeader.R5()
                    .setEventCoding(new Coding().setSystem(EVENT_SYSTEM).setCode(event))
                    .setDefinition(DEFINITION_BASE + event + "/v1");
            CodeableConcept reason = new CodeableConcept()
                    .setCoding(List.of(new Coding().setSystem(OPERATION_SYSTEM).setCode(operation)));
            reason.setText(reasonText);
            header.setReason(reason);
            if (author != null) {
                header.setAuthor(new Reference()
                        .setIdentifier(new Identifier().setSystem(USER_SYSTEM).setValue(author)));
            }
            if (tenant != null) {
                header.setSender(new Reference()
                        .setIdentifier(new Identifier().setSystem(TENANT_SYSTEM).setValue(tenant)));
            }
            if (!focus.isEmpty()) {
                header.setFocus(List.copyOf(focus));
            }
            if (subject != null) {
                header.addExtension(new Extension().setUrl(EXT_SUBJECT).setValueString(subject));
            }
            if (version != null) {
                header.addExtension(new Extension().setUrl(EXT_SUBJECT_VERSION).setValueInteger(version));
            }
            if (withheldReason != null) {
                header.addExtension(new Extension().setUrl(EXT_WITHHELD_REASON).setValueCode(withheldReason));
            }
            Bundle.R5 bundle = new Bundle.R5()
                    .setType("message")
                    .setTimestamp(OffsetDateTime.now())
                    .setIdentifier(
                            key == null
                                    ? null
                                    : new Identifier().setSystem(KEY_SYSTEM).setValue(key));
            bundle.addEntry(new Bundle.Entry().setResource(header));
            entries.forEach(r -> bundle.addEntry(new Bundle.Entry().setResource(r)));
            return bundle;
        }
    }

    /** A request message as read. */
    public record Request(
            String event,
            String operation,
            String idempotencyKey,
            String subject,
            Integer subjectVersion,
            String author,
            String tenant,
            String reasonText,
            String withheldReason,
            List<Reference> focus,
            List<Resource> entries) {

        /** The first entry of {@code type}, untagged. */
        public <T extends Resource> Optional<T> entry(Class<T> type) {
            return entries.stream()
                    .filter(type::isInstance)
                    .filter(r -> tagOf(r) == null)
                    .map(type::cast)
                    .findFirst();
        }

        /** The entry of {@code type} tagged {@code tag}. */
        public <T extends Resource> Optional<T> entry(Class<T> type, String tag) {
            return entries.stream()
                    .filter(type::isInstance)
                    .filter(r -> tag.equals(tagOf(r)))
                    .map(type::cast)
                    .findFirst();
        }

        public boolean isWithheld() {
            return withheldReason != null;
        }
    }

    /** Read a request message; {@code IllegalArgumentException} when it is not one. */
    public static Request read(Bundle.R5 bundle) {
        MessageHeader.R5 header = header(bundle);
        if (header == null || !"message".equals(bundle.getType())) {
            throw new IllegalArgumentException("not a FHIR message: no MessageHeader as the first entry");
        }
        String event =
                header.getEventCoding() == null ? null : header.getEventCoding().getCode();
        String operation = null;
        String reasonText = null;
        if (header.getReason() != null) {
            reasonText = header.getReason().getText();
            if (header.getReason().getCoding() != null) {
                operation = header.getReason().getCoding().stream()
                        .filter(c -> OPERATION_SYSTEM.equals(c.getSystem()))
                        .map(Coding::getCode)
                        .findFirst()
                        .orElse(null);
            }
        }
        return new Request(
                event,
                operation,
                bundle.getIdentifier() == null ? null : bundle.getIdentifier().getValue(),
                header.getExtension(EXT_SUBJECT).map(Extension::getValueString).orElse(null),
                header.getExtension(EXT_SUBJECT_VERSION)
                        .map(Extension::getValueInteger)
                        .orElse(null),
                identifierValue(header.getAuthor()),
                identifierValue(header.getSender()),
                reasonText,
                header.getExtension(EXT_WITHHELD_REASON)
                        .map(Extension::getValueCode)
                        .orElse(null),
                header.getFocus() == null ? List.of() : List.copyOf(header.getFocus()),
                payload(bundle));
    }

    // ---------------------------------------------------------------------------------- outcomes

    /** The ledger status of a settled request, and the {@code response.code} it is sent as. */
    public enum Status {
        ACCEPTED("accepted", "ok"),
        REJECTED("rejected", "fatal-error"),
        FAILED("failed", "transient-error");

        private final String word;
        private final String responseCode;

        Status(String word, String responseCode) {
            this.word = word;
            this.responseCode = responseCode;
        }

        public String word() {
            return word;
        }

        public String responseCode() {
            return responseCode;
        }

        public static Status of(String word) {
            for (Status s : values()) {
                if (s.word.equals(word)) {
                    return s;
                }
            }
            throw new IllegalArgumentException("unknown ledger status " + word);
        }
    }

    /** Start the outcome of request {@code event}/{@code operation}, keyed {@code key}. */
    public static OutcomeBuilder outcome(String event, String operation, String key) {
        return new OutcomeBuilder(event, operation, key);
    }

    /** Builds an outcome message. */
    public static final class OutcomeBuilder {
        private final String event;
        private final String operation;
        private final String key;
        private Status status;
        private String reason;
        private Long requestId;
        private Boolean current;
        private String subject;
        private String author;
        private String tenant;
        private final List<OperationOutcome.R5.Issue> issues = new ArrayList<>();
        private final List<Resource> results = new ArrayList<>();

        private OutcomeBuilder(String event, String operation, String key) {
            this.event = event;
            this.operation = operation;
            this.key = key;
        }

        public OutcomeBuilder status(Status status) {
            this.status = status;
            return this;
        }

        /** The ledger's reason word (IXE.17 § Outcome), carried as an issue of system {@link #REASON_SYSTEM}. */
        public OutcomeBuilder reason(String reason) {
            this.reason = reason;
            return this;
        }

        public OutcomeBuilder requestId(Long id) {
            this.requestId = id;
            return this;
        }

        public OutcomeBuilder current(boolean current) {
            this.current = current;
            return this;
        }

        public OutcomeBuilder subject(String subject) {
            this.subject = subject;
            return this;
        }

        public OutcomeBuilder author(String platformUserId) {
            this.author = platformUserId;
            return this;
        }

        public OutcomeBuilder tenant(String tenant) {
            this.tenant = tenant;
            return this;
        }

        /**
         * One error item, as the upstream gave it.
         *
         * @param type {@code E} or {@code W} (a KIRST {@code vead} type), or a FHIR severity
         */
        public OutcomeBuilder issue(String type, String code, String element, String message) {
            issues.add(IxeMessage.issue(type, code, element, message));
            return this;
        }

        public OutcomeBuilder issue(OperationOutcome.R5.Issue issue) {
            if (issue != null) {
                issues.add(issue);
            }
            return this;
        }

        /** A result entry: a FHIR resource, an exchange model or a {@code Parameters}. */
        public OutcomeBuilder result(Resource resource) {
            if (resource != null) {
                results.add(resource);
            }
            return this;
        }

        public Bundle.R5 build() {
            Objects.requireNonNull(status, "status");
            List<OperationOutcome.R5.Issue> all = new ArrayList<>(issues);
            if (reason != null) {
                all.add(new OperationOutcome.R5.Issue()
                        .setSeverity(status == Status.ACCEPTED ? "information" : "error")
                        .setCode("processing")
                        .setDetails(new CodeableConcept()
                                .setCoding(List.of(
                                        new Coding().setSystem(REASON_SYSTEM).setCode(reason)))));
            }
            OperationOutcome.R5 outcome = all.isEmpty() ? null : new OperationOutcome.R5().setIssue(all);
            if (outcome != null) {
                outcome.setId("outcome");
            }
            MessageHeader.R5.Response response = new MessageHeader.R5.Response()
                    .setIdentifier(
                            key == null
                                    ? null
                                    : new Identifier().setSystem(KEY_SYSTEM).setValue(key))
                    .setCode(status.responseCode())
                    .setDetails(outcome == null ? null : new Reference().setReference("#outcome"));
            MessageHeader.R5 header = new MessageHeader.R5()
                    .setEventCoding(new Coding().setSystem(EVENT_SYSTEM).setCode(event))
                    .setDefinition(DEFINITION_BASE + event + "/v1")
                    .setResponse(response);
            if (operation != null) {
                header.setReason(new CodeableConcept()
                        .setCoding(
                                List.of(new Coding().setSystem(OPERATION_SYSTEM).setCode(operation))));
            }
            if (author != null) {
                header.setAuthor(new Reference()
                        .setIdentifier(new Identifier().setSystem(USER_SYSTEM).setValue(author)));
            }
            if (tenant != null) {
                header.setSender(new Reference()
                        .setIdentifier(new Identifier().setSystem(TENANT_SYSTEM).setValue(tenant)));
            }
            header.addExtension(new Extension().setUrl(EXT_LEDGER_STATUS).setValueCode(status.word()));
            if (subject != null) {
                header.addExtension(new Extension().setUrl(EXT_SUBJECT).setValueString(subject));
            }
            if (requestId != null) {
                header.addExtension(new Extension().setUrl(EXT_REQUEST_ID).setValueString(String.valueOf(requestId)));
            }
            if (current != null) {
                header.addExtension(new Extension().setUrl(EXT_CURRENT).setValueBoolean(current));
            }
            Bundle.R5 bundle = new Bundle.R5().setType("message").setTimestamp(OffsetDateTime.now());
            bundle.addEntry(new Bundle.Entry().setResource(header));
            if (outcome != null) {
                bundle.addEntry(new Bundle.Entry().setResource(outcome));
            }
            results.forEach(r -> bundle.addEntry(new Bundle.Entry().setResource(r)));
            return bundle;
        }
    }

    /** An outcome message as read. */
    public record Outcome(
            String event,
            String operation,
            String idempotencyKey,
            Status status,
            String reason,
            Long requestId,
            Boolean current,
            String subject,
            String author,
            String tenant,
            List<OperationOutcome.R5.Issue> issues,
            List<Resource> results) {

        /** {@code true} unless the ledger said otherwise; an outcome without the flag predates it. */
        public boolean isCurrent() {
            return current == null || current;
        }

        public <T extends Resource> Optional<T> result(Class<T> type) {
            return results.stream().filter(type::isInstance).map(type::cast).findFirst();
        }

        /** The error items, without the ledger's own reason. */
        public List<OperationOutcome.R5.Issue> errors() {
            return issues.stream().filter(i -> !isReasonIssue(i)).toList();
        }

        /**
         * The outcome in the legacy shape of IXE.17 § Outcome ({@code id}, {@code event}, {@code operation},
         * {@code subject}, {@code idempotencyKey}, {@code requestedBy}, {@code status}, {@code result}, {@code errors}
         * as {@code [{type, code, element, message}]}, {@code reason}, {@code current}, {@code tenant}), so a consumer
         * that reads the message keeps its own field handling.
         */
        public java.util.Map<String, Object> legacy() {
            java.util.Map<String, Object> m = new java.util.LinkedHashMap<>();
            m.put("id", requestId);
            m.put("event", event);
            m.put("operation", operation);
            m.put("subject", subject);
            m.put("idempotencyKey", idempotencyKey);
            m.put("requestedBy", author);
            m.put("status", status.word());
            java.util.Map<String, Object> result =
                    result(Parameters.R5.class).map(IxeMessage::map).orElse(null);
            m.put("result", result);
            List<java.util.Map<String, Object>> errs = new ArrayList<>();
            for (OperationOutcome.R5.Issue i : errors()) {
                java.util.Map<String, Object> e = new java.util.LinkedHashMap<>();
                e.put("type", "warning".equals(i.getSeverity()) ? "W" : "E");
                e.put("code", codeOf(i));
                e.put(
                        "element",
                        i.getExpression() == null || i.getExpression().isEmpty()
                                ? null
                                : i.getExpression().get(0));
                e.put("message", i.getDiagnostics());
                errs.add(e);
            }
            m.put("errors", errs);
            m.put("reason", reason);
            m.put("current", isCurrent());
            m.put("tenant", tenant);
            return m;
        }
    }

    /** Read an outcome message; {@code IllegalArgumentException} when it is not one. */
    public static Outcome readOutcome(Bundle.R5 bundle) {
        MessageHeader.R5 header = header(bundle);
        if (header == null || header.getResponse() == null) {
            throw new IllegalArgumentException("not an outcome message: no MessageHeader.response");
        }
        List<Resource> payload = payload(bundle);
        List<OperationOutcome.R5.Issue> issues = new ArrayList<>();
        List<Resource> results = new ArrayList<>();
        for (Resource r : payload) {
            if (r instanceof OperationOutcome.R5 oo && "outcome".equals(oo.getId())) {
                if (oo.getIssue() != null) {
                    issues.addAll(oo.getIssue());
                }
            } else {
                results.add(r);
            }
        }
        String reason = issues.stream()
                .filter(IxeMessage::isReasonIssue)
                .map(i -> i.getDetails().getCoding().get(0).getCode())
                .findFirst()
                .orElse(null);
        String operation = header.getReason() == null || header.getReason().getCoding() == null
                ? null
                : header.getReason().getCoding().stream()
                        .filter(c -> OPERATION_SYSTEM.equals(c.getSystem()))
                        .map(Coding::getCode)
                        .findFirst()
                        .orElse(null);
        String requestId = header.getExtension(EXT_REQUEST_ID)
                .map(Extension::getValueString)
                .orElse(null);
        return new Outcome(
                header.getEventCoding() == null ? null : header.getEventCoding().getCode(),
                operation,
                header.getResponse().getIdentifier() == null
                        ? null
                        : header.getResponse().getIdentifier().getValue(),
                header.getExtension(EXT_LEDGER_STATUS)
                        .map(Extension::getValueCode)
                        .map(Status::of)
                        .orElse(statusOfResponse(header.getResponse().getCode())),
                reason,
                requestId == null ? null : Long.valueOf(requestId),
                header.getExtension(EXT_CURRENT).map(Extension::getValueBoolean).orElse(null),
                header.getExtension(EXT_SUBJECT).map(Extension::getValueString).orElse(null),
                identifierValue(header.getAuthor()),
                identifierValue(header.getSender()),
                List.copyOf(issues),
                List.copyOf(results));
    }

    /**
     * An {@code OperationOutcome} issue from a KIRST-style error item: {@code E} → {@code error},
     * {@code W} → {@code warning}; the upstream's code in {@code details}, the element in {@code
     * expression}, the message verbatim in {@code diagnostics}.
     */
    public static OperationOutcome.R5.Issue issue(String type, String code, String element, String message) {
        String severity = switch (type == null ? "" : type) {
            case "W", "w", "warning" -> "warning";
            case "I", "i", "information" -> "information";
            case "F", "fatal" -> "fatal";
            default -> "error";
        };
        OperationOutcome.R5.Issue issue = new OperationOutcome.R5.Issue()
                .setSeverity(severity)
                .setCode("error".equals(severity) ? "business-rule" : "informational")
                .setDiagnostics(message);
        if (code != null) {
            issue.setDetails(new CodeableConcept().setCoding(List.of(new Coding().setCode(code))));
        }
        if (element != null) {
            issue.setExpression(List.of(element));
        }
        return issue;
    }

    /** The code of an issue: the first coding of its {@code details}. */
    public static String codeOf(OperationOutcome.R5.Issue issue) {
        return issue.getDetails() == null
                        || issue.getDetails().getCoding() == null
                        || issue.getDetails().getCoding().isEmpty()
                ? null
                : issue.getDetails().getCoding().get(0).getCode();
    }

    // ------------------------------------------------------------------------ payload conversion

    private static final tools.jackson.databind.json.JsonMapper MODEL_MAPPER = modelMapper();

    private static tools.jackson.databind.json.JsonMapper modelMapper() {
        tools.jackson.databind.module.SimpleModule refs = new tools.jackson.databind.module.SimpleModule();
        refs.addDeserializer(Reference.class, new tools.jackson.databind.ValueDeserializer<Reference>() {
            @Override
            public Reference deserialize(
                    tools.jackson.core.JsonParser p, tools.jackson.databind.DeserializationContext c) {
                if (p.currentToken() == tools.jackson.core.JsonToken.VALUE_STRING) {
                    return new Reference().setReference(p.getString());
                }
                tools.jackson.databind.JsonNode node = p.readValueAsTree();
                return org.helex.forge.jackson.ForgeMapper.instance().treeToValue(node, Reference.class);
            }
        });
        return org.helex.forge.jackson.ForgeMapper.instance()
                .rebuild()
                .addModule(refs)
                .disable(tools.jackson.databind.DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES)
                .build();
    }

    /**
     * A producer's payload map as the exchange model {@code type} (IXE.17 § The message): the models mirror the
     * legacy payloads field for field, so the map converts as it stands; a {@code Reference} field accepts the
     * {@code "Type/id"} string the legacy payload carried. A key the model does not declare is dropped.
     */
    public static <T extends Resource> T model(Class<T> type, java.util.Map<String, ?> payload) {
        return MODEL_MAPPER.convertValue(payload == null ? java.util.Map.of() : payload, type);
    }

    /**
     * A {@code Parameters} of a result as a map — a part as a nested map, a repeated name or a parameter marked
     * {@link #EXT_LIST} as a list.
     */
    public static java.util.Map<String, Object> map(Parameters.R5 parameters) {
        java.util.Map<String, Object> out = new java.util.LinkedHashMap<>();
        if (parameters != null && parameters.getParameter() != null) {
            parameters.getParameter().forEach(p -> put(out, p));
        }
        return out;
    }

    private static void put(java.util.Map<String, Object> out, Parameters.R5.Parameter p) {
        Object value;
        if (p.getPart() != null && !p.getPart().isEmpty()) {
            java.util.Map<String, Object> nested = new java.util.LinkedHashMap<>();
            p.getPart().forEach(part -> put(nested, part));
            value = nested;
        } else if (p.getValueBoolean() != null) {
            value = p.getValueBoolean();
        } else if (p.getValueInteger() != null) {
            value = p.getValueInteger();
        } else if (p.getValueDecimal() != null) {
            value = p.getValueDecimal();
        } else if (p.getValueString() != null) {
            value = p.getValueString();
        } else if (p.getValueCode() != null) {
            value = p.getValueCode();
        } else if (p.getValueDateTime() != null) {
            value = p.getValueDateTime().toString();
        } else if (p.getValueDate() != null) {
            value = p.getValueDate().toString();
        } else if (p.getValueReference() != null) {
            value = p.getValueReference().getReference();
        } else {
            value = null;
        }
        Object before = out.get(p.getName());
        if (isListElement(p)) {
            java.util.List<Object> l;
            if (before instanceof java.util.List<?> list) {
                @SuppressWarnings("unchecked")
                java.util.List<Object> existing = (java.util.List<Object>) list;
                l = existing;
            } else {
                l = new ArrayList<>();
                if (out.containsKey(p.getName())) {
                    l.add(before);
                }
                out.put(p.getName(), l);
            }
            l.add(value);
        } else if (before == null && !out.containsKey(p.getName())) {
            out.put(p.getName(), value);
        } else if (before instanceof java.util.List<?> list) {
            @SuppressWarnings("unchecked")
            java.util.List<Object> l = (java.util.List<Object>) list;
            l.add(value);
        } else {
            java.util.List<Object> l = new ArrayList<>();
            l.add(before);
            l.add(value);
            out.put(p.getName(), l);
        }
    }

    private static boolean isListElement(Parameters.R5.Parameter p) {
        return p.getExtension(EXT_LIST).map(Extension::getValueBoolean).orElse(Boolean.FALSE);
    }

    /**
     * A result map as a {@code Parameters}: a nested map as parts, a list as repeated parameters of one name,
     * each marked {@link #EXT_LIST} so {@link #map} reads it back as a list whatever its size.
     */
    public static Parameters.R5 parameters(java.util.Map<String, ?> result) {
        Parameters.R5 p = new Parameters.R5();
        if (result != null) {
            result.forEach((name, value) -> addParameter(name, value, p::addParameter));
        }
        return p;
    }

    private static void addParameter(
            String name, Object value, java.util.function.Consumer<Parameters.R5.Parameter> sink) {
        if (value == null) {
            return;
        }
        if (value instanceof java.util.List<?> list) {
            list.forEach(v -> addParameter(name, v, param -> {
                if (!isListElement(param)) {
                    param.addExtension(new Extension().setUrl(EXT_LIST).setValueBoolean(true));
                }
                sink.accept(param);
            }));
            return;
        }
        Parameters.R5.Parameter param = new Parameters.R5.Parameter(name);
        if (value instanceof java.util.Map<?, ?> m) {
            m.forEach((k, v) -> addParameter(String.valueOf(k), v, param::addPart));
        } else if (value instanceof Boolean b) {
            param.setValueBoolean(b);
        } else if (value instanceof Integer i) {
            param.setValueInteger(i);
        } else if (value instanceof Long l && l >= Integer.MIN_VALUE && l <= Integer.MAX_VALUE) {
            param.setValueInteger(l.intValue());
        } else if (value instanceof Number n && !(value instanceof Long)) {
            param.setValueDecimal(new java.math.BigDecimal(n.toString()));
        } else {
            param.setValueString(String.valueOf(value));
        }
        sink.accept(param);
    }

    // ----------------------------------------------------------------------------------- helpers

    private static boolean isReasonIssue(OperationOutcome.R5.Issue i) {
        return i.getDetails() != null
                && i.getDetails().getCoding() != null
                && !i.getDetails().getCoding().isEmpty()
                && REASON_SYSTEM.equals(i.getDetails().getCoding().get(0).getSystem());
    }

    private static Status statusOfResponse(String code) {
        if ("ok".equals(code)) {
            return Status.ACCEPTED;
        }
        return "transient-error".equals(code) ? Status.FAILED : Status.REJECTED;
    }

    private static MessageHeader.R5 header(Bundle.R5 bundle) {
        if (bundle == null || bundle.getEntry() == null || bundle.getEntry().isEmpty()) {
            return null;
        }
        Resource first = bundle.getEntry().get(0).getResource();
        return first instanceof MessageHeader.R5 h ? h : null;
    }

    private static List<Resource> payload(Bundle.R5 bundle) {
        List<Resource> out = new ArrayList<>();
        for (int i = 1; i < bundle.getEntry().size(); i++) {
            Resource r = bundle.getEntry().get(i).getResource();
            if (r != null) {
                out.add(r);
            }
        }
        return out;
    }

    private static String tagOf(Resource r) {
        if (r.getMeta() == null || r.getMeta().getTag() == null) {
            return null;
        }
        return r.getMeta().getTag().stream()
                .filter(t -> TAG_SYSTEM.equals(t.getSystem()))
                .map(Coding::getCode)
                .findFirst()
                .orElse(null);
    }

    private static String identifierValue(Reference ref) {
        return ref == null || ref.getIdentifier() == null
                ? null
                : ref.getIdentifier().getValue();
    }
}

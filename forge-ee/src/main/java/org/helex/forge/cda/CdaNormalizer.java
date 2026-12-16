package org.helex.forge.cda;

import org.w3c.dom.Document;
import org.w3c.dom.Node;

/**
 * One repair applied to a document on its way out (after it is built, before it is validated and
 * sent) or on its way in (after it is received, before it is read).
 *
 * <p>The national schemas and samples are not always consistent with each other, and what the
 * national validator accepts is not always what the published schema says. A normalizer bridges
 * one such known gap — drop an element the other side rejects, move a value to where it is
 * accepted — on the serialized document, so it can touch anything, including content the
 * generated classes only carry as raw XML. Normalizers run in order (see {@link
 * CdaXml#normalize}), each on the result of the one before, and must record every change they
 * make: a sent document has to be explainable against the one that was built, a read document
 * against the one that was received.
 *
 * <p>Which normalizers apply, in each direction, is the adapter's decision, per template version and rule-set
 * revision; Forge only runs them. {@link CdaNormalizers} has the ready-made ones.
 */
public interface CdaNormalizer {

    /** A stable name for the change log, e.g. {@code published-schema-specimen}. */
    String name();

    /** Repairs {@code document} in place, recording each change on {@code changes}. */
    void normalize(Document document, Changes changes);

    /** Where a normalizer records what it changed. */
    @FunctionalInterface
    interface Changes {

        /**
         * Records a change to {@code node}; call it BEFORE removing or moving the node, so its
         * path is the one it had in the document as given.
         */
        void record(Node node, String description);
    }
}

package org.helex.forge.cda;

import java.util.List;

/**
 * A document after normalization: the bytes to go on with (outbound: validate, seal, send;
 * inbound: read) and what the normalizers changed on the way.
 *
 * @param xml the serialized document, UTF-8
 * @param changes every change, in the order made
 */
public record NormalizedCda(byte[] xml, List<Change> changes) {

    public NormalizedCda {
        changes = List.copyOf(changes);
    }

    /**
     * One change.
     *
     * @param normalizer the {@link CdaNormalizer#name()} that made it
     * @param path where, in the document as given: {@code /ClinicalDocument/component[1]/…/ext:specimen[1]}
     *     (local names, {@code ext:} for the national extension namespace, 1-based positions
     *     among same-named siblings; {@code @name} for an attribute)
     * @param description why
     */
    public record Change(String normalizer, String path, String description) {}
}

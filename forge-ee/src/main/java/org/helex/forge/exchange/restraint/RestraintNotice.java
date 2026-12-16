package org.helex.forge.exchange.restraint;

import java.time.OffsetDateTime;
import java.util.List;
import javax.annotation.processing.Generated;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Accessors;
import org.helex.forge.datatype.BackboneElement;
import org.helex.forge.exchange.ExchangeResource;
import org.helex.forge.validation.TypeForged;

/**
 * Restraint notice (message model)
 *
 * <p>A notice of a restraint to the health authority (IXE.36), as psy hands it to the ledger. One
 * entry of the request message of the event restraint-notice (IXE.17 § The message).
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/message/restraint/restraint-notice")
public class RestraintNotice extends ExchangeResource {
    /**
     * Restraint
     *
     * <p>The local id of the restraint record.
     */
    private String restraintId;

    /**
     * Provider
     *
     * <p>The provider the restraint happened at, as the authority knows it.
     */
    private String provider;

    /**
     * Unit
     *
     * <p>The ward, as a reference.
     */
    private String unit;

    /**
     * Patient
     *
     * <p>Who was restrained.
     */
    private Patient patient;

    /**
     * Measures
     *
     * <p>Each restraint measure with its time.
     */
    private List<Types> types;

    /**
     * Duration
     *
     * <p>Continuous minutes of restraint.
     */
    private Long durationMinutes;

    /**
     * Reason categories
     *
     * <p>Why the patient was restrained.
     */
    private List<String> reasonCategories;

    /**
     * Decided by
     *
     * <p>The doctor who decided.
     */
    private DecidedBy decidedBy;

    /**
     * Involuntary episode
     *
     * <p>The involuntary treatment episode the restraint belongs to.
     */
    private InvoluntaryEpisode involuntaryEpisode;

    /**
     * Checks
     *
     * <p>The observation checks of the restraint.
     */
    private Checks checks;

    /**
     * Debrief done
     *
     * <p>Whether the debrief was held.
     */
    private Boolean debriefDone;

    /**
     * Reported by
     *
     * <p>Who reported the notice.
     */
    private String reportedBy;

    /**
     * Patient
     *
     * <p>Who was restrained.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class Patient extends BackboneElement {
        /**
         * Identifier
         *
         * <p>The patient's national identifier.
         */
        private String identifier;

        /**
         * Birth date
         *
         * <p>As recorded.
         */
        private String birthDate;

        /**
         * Gender
         *
         * <p>As recorded.
         */
        private String gender;
    }

    /**
     * Measures
     *
     * <p>Each restraint measure with its time.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class Types extends BackboneElement {
        /**
         * Measure
         *
         * <p>The restraint measure.
         */
        private String type;

        /**
         * Started
         *
         * <p>When it started.
         */
        private OffsetDateTime startedAt;

        /**
         * Ended
         *
         * <p>When it ended; the authority refuses a notice with a measure still running.
         */
        private OffsetDateTime endedAt;
    }

    /**
     * Decided by
     *
     * <p>The doctor who decided.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class DecidedBy extends BackboneElement {
        /**
         * Practitioner code
         *
         * <p>The doctor's national code.
         */
        private String practitionerCode;

        /**
         * Name
         *
         * <p>The doctor's name.
         */
        private String name;
    }

    /**
     * Involuntary episode
     *
     * <p>The involuntary treatment episode the restraint belongs to.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class InvoluntaryEpisode extends BackboneElement {
        /**
         * Legal basis
         *
         * <p>The legal basis of the episode.
         */
        private String legalBasis;

        /**
         * Started
         *
         * <p>When the episode started.
         */
        private OffsetDateTime startedAt;
    }

    /**
     * Checks
     *
     * <p>The observation checks of the restraint.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class Checks extends BackboneElement {
        /**
         * Due
         *
         * <p>Checks due.
         */
        private Integer due;

        /**
         * Done
         *
         * <p>Checks done.
         */
        private Integer done;

        /**
         * Missed
         *
         * <p>Checks missed.
         */
        private Integer missed;
    }
}

package org.helex.forge.exchange.waitlist;

import java.math.BigDecimal;
import java.time.LocalDate;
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
 * Waitlist report (message model)
 *
 * <p>A periodic waiting-list report to the health authority, as flow hands it to the ledger. One
 * entry of the request message of the event waitlist-report (IXE.17 § The message).
 */
@Getter
@Setter
@Accessors(chain = true)
@Generated("forge-ig-gen")
@TypeForged(url = "https://helex.org/fhir/ixe/StructureDefinition/message/waitlist/waitlist-report")
public class WaitlistReport extends ExchangeResource {
    /**
     * Run
     *
     * <p>The local id of the report run.
     */
    private Long runId;

    /**
     * Period start
     *
     * <p>The first day the report covers.
     */
    private LocalDate periodStart;

    /**
     * Period end
     *
     * <p>The last day the report covers.
     */
    private LocalDate periodEnd;

    /**
     * Snapshot
     *
     * <p>When the waiting list was read.
     */
    private OffsetDateTime snapshotAt;

    /**
     * Channel
     *
     * <p>Whether the report is sent electronically or exported as a file.
     */
    private String channel;

    /**
     * Content hash
     *
     * <p>The hash of the report content.
     */
    private String contentHash;

    /**
     * Format
     *
     * <p>The report format.
     */
    private String format;

    /**
     * Supersedes
     *
     * <p>The run this report replaces.
     */
    private Long supersedes;

    /**
     * Content
     *
     * <p>The rows of the report.
     */
    private List<Content> content;

    /**
     * Content
     *
     * <p>The rows of the report.
     */
    @Getter
    @Setter
    @Accessors(chain = true)
    public static class Content extends BackboneElement {
        /**
         * National specialty
         *
         * <p>The national specialty of the row.
         */
        private String nationalSpecialty;

        /**
         * National service
         *
         * <p>The national service of the row.
         */
        private String nationalService;

        /**
         * Priority
         *
         * <p>The priority of the row.
         */
        private String priority;

        /**
         * Waiting
         *
         * <p>Patients waiting.
         */
        private Integer waiting;

        /**
         * Median wait
         *
         * <p>The median wait in days.
         */
        private BigDecimal medianWaitDays;

        /**
         * Maximum wait
         *
         * <p>The longest wait in days.
         */
        private Integer maxWaitDays;

        /**
         * Over maximum
         *
         * <p>Patients waiting longer than allowed.
         */
        private Integer overMax;

        /**
         * Added
         *
         * <p>Patients added in the period.
         */
        private Integer added;

        /**
         * Booked
         *
         * <p>Patients booked in the period.
         */
        private Integer booked;

        /**
         * Removed
         *
         * <p>Patients removed in the period.
         */
        private Integer removed;
    }
}

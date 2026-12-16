package org.helex.forge.ig.gen;

import com.squareup.javapoet.ClassName;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.LinkedHashMap;
import java.util.Map;
import org.helex.forge.modelgen.GenerationException;
import org.helex.forge.modelgen.LogicalModelEmitter;
import org.helex.forge.modelgen.LogicalModelSpec;
import org.helex.forge.modelgen.ModelStyle;
import org.helex.forge.modelgen.TypeNaming;
import org.helex.forge.modelgen.WireOptions;

/**
 * Generates Java from the ixe Implementation Guide's logical models ({@code forge-ig/}).
 *
 * <p>One IG, two layers, and the split is the point. The <strong>wire</strong> layer is
 * registry-shaped — Estonian element names, {@code xsd:sequence} order, the KIRST producer
 * namespace — and is what a conformance {@code $validate} checks a SOAP body against. The
 * <strong>exchange</strong> layer is country-neutral with English field names and is what crosses
 * RabbitMQ between a business module and ixe. Keeping them apart is what lets {@code cdr} depend on
 * a typed payload without taking on X-Road vocabulary.
 *
 * <p>Both layers hold to one rule: <strong>the Java class name equals the model's {@code name} in
 * the IG, verbatim.</strong> It is why the exchange classes keep their {@code Incapacity} prefix
 * despite already sitting in an {@code incapacity} package — the stutter is cheaper than a
 * generator that renames the published model, which is how two names for one thing start. The
 * emitter derives names from the URL rather than from {@code name} (a cross-reference is only a URL
 * string, with no StructureDefinition in hand), so the equality is a claim about this configuration
 * and {@code IgModelGeneratorTest} is what holds it up.
 */
public final class IgModelGenerator {

    private static final String GENERATOR_NAME = "forge-ig-gen";

    /** Models the ixe IG publishes, flat and kebab-case as SUSHI writes them. */
    private static final String WIRE_URL = "^https://tervisekassa\\.ee/fhir/kirst/StructureDefinition/(.+)$";

    private static final String EXCHANGE_URL = "^https://helex\\.org/fhir/ixe/StructureDefinition/(incapacity-.+)$";

    /**
     * The message models of the ledger events (IXE.17 § The message): one sub-package per exchange
     * family, read off the url — {@code …/StructureDefinition/message/restraint/restraint-notice} is
     * {@code org.helex.forge.exchange.restraint.RestraintNotice}.
     */
    private static final String MESSAGE_URL =
            "^https://helex\\.org/fhir/ixe/StructureDefinition/message/([a-z][a-z0-9]*)/([a-z0-9-]+)$";

    /**
     * What every exchange and message model extends: a resource of its own, so it travels as an
     * entry of a FHIR message {@code Bundle} (IXE.17 § The message, product owner 2026-11-22).
     */
    private static final ClassName EXCHANGE_RESOURCE = ClassName.get("org.helex.forge.exchange", "ExchangeResource");

    /** Retseptikeskus publishes under its own registry segment, like KIRST does. */
    private static final String RETS_URL = "^https://tervisekassa\\.ee/fhir/rets/StructureDefinition/(.+)$";

    private static final ClassName RETS_NS = ClassName.get("org.helex.forge.xroad.rets", "RetsNs");

    /** What {@code RetsNs.NS} holds; see {@link #KIRST_NAMESPACE} for why it is stated here. */
    private static final String RETS_NAMESPACE = "http://rets.x-road.eu";

    private static final ClassName KIRST_NS = ClassName.get("org.helex.forge.xroad.kirst.common", "KirstNs");

    /**
     * What {@code KirstNs.NS} holds. Stated so a model declaring this same namespace is emitted as
     * the constant rather than as a second copy of the URI; the IG keeps declaring it per model,
     * because the namespace is part of the wire shape a validator checks.
     */
    private static final String KIRST_NAMESPACE = "http://kirst.x-road.eu";

    /**
     * Reads {@code forge-ig/wire/kirst/java-packages.txt}: model name -> {@code sub.package.Class}.
     *
     * <p>The sub-package a KIRST model belongs to is a property of the <em>schema</em>, not of this
     * file: a data type owned by one service family goes to that family's package, and one reached
     * by several goes to {@code common}. Only {@code kirst.wsdl} says which, so
     * {@code gen-xroad-fsh.py} measures it there and commits the answer; this reads it. A map of
     * names here instead would not change when {@code operations.txt} widens, which is exactly when
     * it would need to — the four types this used to list by hand were the four that happened to be
     * modelled at the time.
     *
     * <p>Routing is what makes the generated layer meet the hand-written one: the emitter preserves
     * any target file lacking its {@code @Generated} marker, so routing a model onto an existing
     * class makes that class win while every generated cross-reference still resolves to it. Without
     * it the model is emitted again in the default package, giving one schema type two Java classes.
     *
     * <p>Entries may also rename ({@code VeadLoetelu} -> {@code common.Vead}): the schema calls the
     * type {@code veadLoeteluType} and this repo has always called the class {@code Vead}, and a
     * router that could only re-home would emit a second class for the one type.
     */
    static Map<String, String> readPackages(Path manifest) {
        try {
            Map<String, String> routes = new LinkedHashMap<>();
            for (String line : Files.readAllLines(manifest)) {
                String trimmed = line.strip();
                if (trimmed.isEmpty() || trimmed.startsWith("#")) {
                    continue;
                }
                String[] parts = trimmed.split("\\s+");
                if (parts.length != 2) {
                    throw new GenerationException(
                            manifest + ": expected \"ModelName sub.package.ClassName\", got \"" + trimmed + "\"");
                }
                routes.put(parts[0], parts[1]);
            }
            if (routes.isEmpty()) {
                throw new GenerationException(manifest + ": no routes. An empty manifest would send"
                        + " every model to the default package and duplicate the hand-written records.");
            }
            return routes;
        } catch (IOException e) {
            throw new GenerationException("cannot read the Java package manifest " + manifest + ": " + e.getMessage());
        }
    }

    private IgModelGenerator() {}

    /** Registry-shaped records: Jackson XML annotations, element order preserved, KIRST namespace. */
    public static LogicalModelSpec wireSpec(Path input, Path output, Path packages) {
        return LogicalModelSpec.builder()
                .generatorName(GENERATOR_NAME)
                .basePackage("org.helex.forge.xroad.kirst")
                .urlPattern(WIRE_URL)
                // tvl stays the declared default, so a model the manifest does not mention
                // still lands somewhere sane; in practice the manifest names all of them.
                .typeNaming(TypeNaming.fixedSubPackage("tvl", 1).dekebabbed().routing(readPackages(packages)))
                .style(ModelStyle.WIRE_RECORD)
                // Read the one constant the hand-written records read. KIRST is
                // namespace-strict, and a second copy of the URI is a trailing slash away
                // from a round of invalid_soap.
                .wireOptions(WireOptions.constant(KIRST_NS, "NS", KIRST_NAMESPACE))
                .inputDir(input)
                .outputDir(output)
                .build();
    }

    /**
     * Retseptikeskus wire records, flat in {@code org.helex.forge.xroad.rets}.
     *
     * <p>No sub-package and no routing table, which is the difference from KIRST and is earned
     * rather than chosen: nothing hand-written models this registry, so there are no existing
     * classes for a generated type to be reconciled with, and no type here is shared with another
     * producer. One package for one producer is the flat shape {@link TypeNaming} documents for an
     * X-Road service; the base package already names the registry, so a sub-package would only
     * repeat it.
     */
    public static LogicalModelSpec retsWireSpec(Path input, Path output) {
        return LogicalModelSpec.builder()
                .generatorName(GENERATOR_NAME)
                .basePackage("org.helex.forge.xroad.rets")
                .urlPattern(RETS_URL)
                .typeNaming(TypeNaming.fromGroups(0, 1).dekebabbed())
                .style(ModelStyle.WIRE_RECORD)
                .wireOptions(WireOptions.constant(RETS_NS, "NS", RETS_NAMESPACE))
                .inputDir(input)
                .outputDir(output)
                .build();
    }

    /** Country-neutral payloads: resource-like Lombok POJOs over {@code ExchangeResource}. */
    public static LogicalModelSpec exchangeSpec(Path input, Path output) {
        return LogicalModelSpec.builder()
                .generatorName(GENERATOR_NAME)
                .basePackage("org.helex.forge.exchange")
                .urlPattern(EXCHANGE_URL)
                .typeNaming(TypeNaming.fixedSubPackage("incapacity", 1).dekebabbed())
                .style(ModelStyle.LOMBOK_POJO)
                .fallbackSuperclass(EXCHANGE_RESOURCE)
                .inputDir(input)
                .outputDir(output)
                .build();
    }

    /** The ledger's message models: resource-like Lombok POJOs, one sub-package per family. */
    public static LogicalModelSpec messageSpec(Path input, Path output) {
        return LogicalModelSpec.builder()
                .generatorName(GENERATOR_NAME)
                .basePackage("org.helex.forge.exchange")
                .urlPattern(MESSAGE_URL)
                .typeNaming(TypeNaming.fromGroups(1, 2).dekebabbed())
                .style(ModelStyle.LOMBOK_POJO)
                .fallbackSuperclass(EXCHANGE_RESOURCE)
                .inputDir(input)
                .outputDir(output)
                .build();
    }

    /** The layer a run generates. */
    public enum Layer {
        WIRE,
        RETS_WIRE,
        EXCHANGE,
        MESSAGE;

        static Layer parse(String raw) {
            return switch (raw) {
                case "wire" -> WIRE;
                case "rets-wire" -> RETS_WIRE;
                case "exchange" -> EXCHANGE;
                case "message" -> MESSAGE;
                default ->
                    throw new IllegalArgumentException(
                            "--layer must be wire, rets-wire, exchange or message, was " + raw);
            };
        }

        /**
         * @param packages the Java package manifest; required by {@code wire} and rejected by the
         *     others, which are single-package layers with nothing hand-written to reconcile with.
         */
        LogicalModelSpec spec(Path input, Path output, Path packages) {
            if ((this == WIRE) != (packages != null)) {
                throw new IllegalArgumentException(
                        this == WIRE
                                ? "--layer wire needs --packages: without it every model lands in tvl and"
                                        + " duplicates the hand-written records in erk, leping, rta and common"
                                : "--packages is only for --layer wire; " + this + " is a single-package layer");
            }
            return switch (this) {
                case WIRE -> wireSpec(input, output, packages);
                case RETS_WIRE -> retsWireSpec(input, output);
                case EXCHANGE -> exchangeSpec(input, output);
                case MESSAGE -> messageSpec(input, output);
            };
        }
    }

    public static void main(String[] args) throws Exception {
        Layer layer = null;
        Path input = null;
        Path output = null;
        Path packages = null;
        for (int i = 0; i < args.length; i++) {
            switch (args[i]) {
                case "--layer" -> layer = Layer.parse(args[++i]);
                case "--input" -> input = Paths.get(args[++i]);
                case "--output" -> output = Paths.get(args[++i]);
                case "--packages" -> packages = Paths.get(args[++i]);
                case "-h", "--help" -> {
                    printUsage();
                    return;
                }
                default -> {
                    System.err.println("unknown argument: " + args[i]);
                    printUsage();
                    System.exit(2);
                }
            }
        }
        if (layer == null || input == null || output == null) {
            printUsage();
            System.exit(2);
        }
        try {
            new LogicalModelEmitter(layer.spec(input, output, packages)).run();
        } catch (GenerationException e) {
            System.err.println("error: " + e.getMessage());
            System.exit(1);
        }
    }

    private static void printUsage() {
        System.err.println("""
                Usage: IgModelGenerator --layer <wire|rets-wire|exchange|message> --input <dir> --output <dir>
                  --layer   wire      KIRST registry-shaped records -> forge-ee (xroad.kirst)
                            rets-wire Retseptikeskus registry-shaped records -> forge-ee (xroad.rets)
                            exchange  country-neutral payloads -> forge-ee (exchange)
                            message   the ledger's message models -> forge-ee (exchange.message)
                  --input   Directory of StructureDefinition-*.json, normally
                            forge-ig/generated/{kirst-wire,rets-wire,exchange,message}.
                  --output  Java sources root of the target module.
                  --packages  wire only: forge-ig/wire/kirst/java-packages.txt, the
                            measured model -> Java sub-package map.
                """);
    }
}

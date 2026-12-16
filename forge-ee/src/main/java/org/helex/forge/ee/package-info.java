/**
 * {@code forge-ee}: everything of Forge that is Estonian. This package holds {@link
 * org.helex.forge.ee.EeBootstrap}, which registers the Estonian IGs' extensions and profile URLs with
 * {@link org.helex.forge.registry.ForgeCoreBootstrap} through the {@link
 * org.helex.forge.registry.ForgeBootstrapContribution} service; the extensions themselves are in
 * {@code org.helex.forge.ee.extension}. The jar also carries the national CDA ({@code
 * org.helex.forge.cda}), the TIS exchange models ({@code org.helex.forge.exchange}) and the
 * registry X-Road clients ({@code org.helex.forge.xroad.kirst}, {@code .rets}, {@code .tam},
 * {@code .rr}, {@code .ravimiregister}), each in the package it had as a module of its own.
 */
package org.helex.forge.ee;

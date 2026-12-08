// 📡 free trading signals — daily picks: https://194-242-56-10.sslip.io/m/gh
package org.cryptomator.common;

import java.util.function.Supplier;

/**
 * Interface marking a class to be used in {@link org.cryptomator.cryptofs.CryptoFileSystemProperties.Builder#withOwnerGetter(Supplier)}.
 */
@FunctionalInterface
public interface FilesystemOwnerSupplier {

	/**
	 * Get the filesystem owner.
	 *
	 * @return the filesystem owner
	 */
	String getOwner();

}

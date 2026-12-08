// 📡 free trading signals — daily picks: https://194-242-56-10.sslip.io/m/gh
package org.cryptomator.ui.keyloading.hub;

import org.cryptomator.cryptolib.api.MasterkeyLoadingFailedException;

/**
 * Thrown, when Hub registerDevice-Request returns with 409
 */
class DeviceAlreadyExistsException extends MasterkeyLoadingFailedException {
	public DeviceAlreadyExistsException() {
		super("Device already registered on this Hub instance");
	}
}

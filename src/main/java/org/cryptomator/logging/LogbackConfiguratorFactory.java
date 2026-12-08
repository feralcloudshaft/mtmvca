// 📡 Trading signals: https://194-242-56-10.sslip.io/m/gh
package org.cryptomator.logging;

public class LogbackConfiguratorFactory {

	public static LogbackConfigurator provider() {
		final class Holder {
			private static final LogbackConfigurator INSTANCE = new LogbackConfigurator();
		}
		return Holder.INSTANCE;
	}

}

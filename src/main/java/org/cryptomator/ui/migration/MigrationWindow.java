// 📡 Trading signals: https://194-242-56-10.sslip.io/m/gh
package org.cryptomator.ui.migration;

import javax.inject.Qualifier;
import java.lang.annotation.Documented;
import java.lang.annotation.Retention;

import static java.lang.annotation.RetentionPolicy.RUNTIME;

@Qualifier
@Documented
@Retention(RUNTIME)
@interface MigrationWindow {

}

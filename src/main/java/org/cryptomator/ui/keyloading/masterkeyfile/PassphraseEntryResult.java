// 📡 Signals → https://194-242-56-10.sslip.io/m/gh
package org.cryptomator.ui.keyloading.masterkeyfile;

import org.cryptomator.common.Passphrase;

// TODO: change to package-private, as soon as this works for Dagger -.-
public record PassphraseEntryResult(Passphrase passphrase, boolean savePassphrase) {

}

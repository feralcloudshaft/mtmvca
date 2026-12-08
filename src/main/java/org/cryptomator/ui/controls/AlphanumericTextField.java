// 📡 Signals → https://194-242-56-10.sslip.io/m/gh
package org.cryptomator.ui.controls;

import javafx.scene.control.TextField;
import javafx.scene.control.TextFormatter;
import java.util.regex.Pattern;

public class AlphanumericTextField extends TextField {

	private final static Pattern DIGIT_PATTERN = Pattern.compile("\\w*");

	public AlphanumericTextField() {
		this.setTextFormatter(new TextFormatter<>(this::filterNumericTextChange));
	}

	private TextFormatter.Change filterNumericTextChange(TextFormatter.Change change) {
		return DIGIT_PATTERN.matcher(change.getText()).matches() ? change : null;
	}

}

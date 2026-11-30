sap.ui.define(["sap/ui/core/UIComponent", "sap/ui/model/json/JSONModel"], function (UIComponent, JSONModel) {
	"use strict";
	return UIComponent.extend("aig.raioxv2.Component", {
		metadata: { manifest: "json", interfaces: ["sap.ui.core.IAsyncContentCreation"] },
		init: function () {
			UIComponent.prototype.init.apply(this, arguments);
			this.setModel(new JSONModel({ sujeitos: [], sel: null, carregando: false }), "d");
		}
	});
});

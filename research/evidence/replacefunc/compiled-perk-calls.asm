	loc_799
		OP_PreScriptCall
		OP_GetString "installing_qual"
		OP_GetString "sq_rf_stage"
		OP_ScriptFunctionCall "" setdvar 2 2
		OP_DecTop
		OP_PreScriptCall
		OP_GetFunction "" sq_rf_replacement 0 1
		OP_GetFunction maps/mp/zm_nuked_perks turn_perks_on 0 1
		OP_ScriptFunctionCall "" replacefunc 2 2
		OP_DecTop
		OP_PreScriptCall
		OP_GetString "installed_qual"
		OP_GetString "sq_rf_stage"
		OP_ScriptFunctionCall "" setdvar 2 2

		OP_Equal
		OP_JumpOnFalse loc_6D6
		OP_PreScriptCall
		OP_GetString "installing_utility"
		OP_GetString "sq_rf_stage"
		OP_ScriptFunctionCall "" setdvar 2 2
		OP_DecTop
		OP_PreScriptCall
		OP_GetFunction "" sq_rf_flag_set 0 1
		OP_GetFunction common_scripts/utility flag_set 0 1
		OP_ScriptFunctionCall "" replacefunc 2 2
		OP_DecTop
		OP_PreScriptCall
		OP_GetString "installed_utility"
		OP_GetString "sq_rf_stage"
		OP_ScriptFunctionCall "" setdvar 2 2
		OP_DecTop

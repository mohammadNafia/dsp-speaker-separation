function v = get_opt(s, name, def)
%GET_OPT  Field NAME of struct S, or DEF when the field is missing.
if isfield(s, name), v = s.(name); else, v = def; end
end

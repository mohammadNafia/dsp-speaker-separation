function set_seed(s)
%SET_SEED  Make the random numbers repeatable (works on old and new MATLAB).
try
    rng(s);
catch
    randn('state', s); rand('state', s); %#ok<RAND>
end
end

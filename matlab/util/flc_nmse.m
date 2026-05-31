function f = flc_nmse(c, X, Yt)
% FLC_NMSE  Fitness for GA tuning: normalised mean squared error of the FLC
%   built from centre-vector C against target outputs YT on inputs X.
%   Outputs are on a 0-100 scale, so errors are divided by 100 before
%   squaring.  A degenerate FIS (caught) returns a large penalty so the
%   genetic algorithm drives such genomes out of the population.
  try
    fis = build_smartroom_fis(c);
    Yh  = eval_flc(fis, X);
    E   = (Yh - Yt) / 100;
    f   = mean(E(:).^2);
  catch
    f = 1e3;
  end
end

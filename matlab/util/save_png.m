function save_png(figdir, fname)
% SAVE_PNG  Write the current figure to <figdir>/<fname> at 150 dpi.
  out = fullfile(figdir, fname);
  print(out, '-dpng', '-r150');
  printf('  saved %s\n', out);
end

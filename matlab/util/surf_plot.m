function surf_plot(fis, ix, iy, def, oname, oidx, FIG, fname)
% SURF_PLOT  Draw and save an FLC control surface.
%   Output OIDX is plotted against inputs IX and IY (variable indices
%   1=temperature 2=humidity 3=light 4=activity); the other two inputs are
%   held at the defaults in struct DEF.  Saved to <FIG>/<fname>.
  [~, meta] = default_centres();
  rx = meta.range{ix}; ry = meta.range{iy};
  gx = linspace(rx(1), rx(2), 30); gy = linspace(ry(1), ry(2), 30);
  [GX, GY] = meshgrid(gx, gy);
  defv = [def.temperature def.humidity def.light def.activity];
  P = repmat(defv, numel(GX), 1);
  P(:,ix) = GX(:); P(:,iy) = GY(:);
  Y = eval_flc(fis, P);
  Z = reshape(Y(:,oidx), size(GX));
  figure('position',[80 80 720 540]);
  surf(GX, GY, Z); shading interp; colorbar;
  xlabel(meta.names{ix}); ylabel(meta.names{iy}); zlabel([oname ' (%)']);
  title(sprintf('%s control surface', oname));
  view(135, 30);
  save_png(FIG, fname);
end

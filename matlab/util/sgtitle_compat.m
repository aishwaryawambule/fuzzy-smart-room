function sgtitle_compat(s)
% SGTITLE_COMPAT  Add a super-title if the build supports sgtitle; else skip.
  try
    sgtitle(s);
  catch
    % sgtitle unavailable in this build; ignore
  end
end

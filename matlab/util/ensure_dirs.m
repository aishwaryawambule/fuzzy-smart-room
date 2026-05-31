function ensure_dirs(varargin)
% ENSURE_DIRS  Create each directory argument if it does not already exist.
%   ENSURE_DIRS('../figures','../data')
  for i = 1:numel(varargin)
    d = varargin{i};
    if ~exist(d, 'dir'); mkdir(d); end
  end
end

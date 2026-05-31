function [c, meta] = default_centres()
% DEFAULT_CENTRES  Baseline membership-function centres for the smart-room FLC.
%
%   [C, META] = DEFAULT_CENTRES() returns
%     C    : 1x21 row vector of triangular-MF centres (low/med/high per
%            variable), in the variable order
%            temperature, humidity, light, activity, heater, fan, dimmer.
%     META : struct describing each variable:
%              .names  1x7 cellstr of variable names
%              .kind   1x7 cellstr 'input'/'output'
%              .range  1x7 cell of [min max] universes
%
%   These centres are the genome that the genetic algorithm in
%   part2_ga_tune.m perturbs.  They encode common-sense comfort
%   engineering: a cold/comfortable/hot split for temperature, etc.

  meta.names = {'temperature','humidity','light','activity', ...
                'heater','fan','dimmer'};
  meta.kind  = {'input','input','input','input', ...
                'output','output','output'};
  meta.range = {[0 40],[0 100],[0 1000],[0 10], ...
                [0 100],[0 100],[0 100]};

  C = { [12 22 32], ...     % temperature: cold / comfortable / hot   (degC)
        [25 50 75], ...     % humidity:    dry  / normal      / humid (%)
        [150 450 800], ...  % light:       dark / dim         / bright(lx)
        [1.5 5 8.5], ...    % activity:    asleep/relaxed/active      (0-10)
        [10 40 75], ...     % heater:      low / med / high           (%)
        [10 40 75], ...     % fan:         low / med / high           (%)
        [10 45 80] };       % dimmer:      low / med / high           (%)

  c = [C{:}];               % 1x21
end

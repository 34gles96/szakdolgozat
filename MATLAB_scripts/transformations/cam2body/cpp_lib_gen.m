x = zeros(3,1,'single');

cfg = coder.config('lib');
cfg.TargetLang = 'C++';

codegen -config cfg ...
    createTransfromCam2Body ...
    -args {x, x, x, x}
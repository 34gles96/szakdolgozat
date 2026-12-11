x = zeros(3,1,'single');

cfg = coder.config('lib');
cfg.TargetLang = 'C++';

codegen -config cfg ...
    createTransfromCam2Body ...
    -args {x, x, x, x}



%{
% 1. Create your configuration object
cfg = coder.config('lib');
cfg.DataTypeReplacement = 'CDataTypesFixedWidth';

% 2. Define sample arguments for Function 1 (createTransfromCam2Body)
sample_pts = zeros(3, 100);
sample_T   = eye(4);
args_func1 = {sample_pts, sample_T};

% 3. Define sample arguments for Function 2 (e.g., createHomogeneousMatrix)
sample_R   = eye(3);
sample_t   = zeros(3, 1);
args_func2 = {sample_R, sample_t};

% 4. Specify the output folder
outputFolder = fullfile(pwd, 'codegen', 'lib', 'my_matlab_lib');

% 5. Run codegen for BOTH functions together
codegen -config cfg ...
    createTransfromCam2Body -args args_func1 ...
    createHomogeneousMatrix -args args_func2 ...
    -o libmy_matlab_lib ...
    -d outputFolder



}%
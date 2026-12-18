%% build_tank_io.m
% Simulink como PLANTA + I/O (sem controlador). O controlador e o FB rodam
% no OpenPLC. Aqui fica: a dinamica do tanque, o escalonamento do sensor
% (nivel -> valor bruto que vai ao OpenPLC) e os atuadores (valvulas).
%
% Esta versao roda AUTONOMA para teste: as valvulas MV1/MV2 sao Manual Switch
% que voce flipa com dois cliques durante a simulacao (com pacing ligado) para
% ver o tanque encher/drenar e o nivel bruto mudar. Quando for conectar o
% OpenPLC, troca-se:
%   - os Manual Switch das valvulas por um bloco Modbus Client Read (coils 0,1)
%   - o Display do nivel bruto por um bloco Modbus Client Write (holding reg 0)
%
% Uso: execute no MATLAB com Simulink. Rode e flipe MV1/MV2.

model = 'tank_io';
Ts = 1; Tstop = 600;

if bdIsLoaded(model), close_system(model,0); end
if exist([model '.slx'],'file'), delete([model '.slx']); end
new_system(model); open_system(model);

% ---- valvulas de teste (Manual Switch entre 0 e 1) ----
add_block('simulink/Sources/Constant',[model '/MV1_on'], 'Value','1','Position',[20 30 45 50]);
add_block('simulink/Sources/Constant',[model '/MV1_off'],'Value','0','Position',[20 75 45 95]);
add_block('simulink/Signal Routing/Manual Switch',[model '/MV1'],'Position',[80 40 110 85]);

add_block('simulink/Sources/Constant',[model '/MV2_on'], 'Value','1','Position',[20 150 45 170]);
add_block('simulink/Sources/Constant',[model '/MV2_off'],'Value','0','Position',[20 195 45 215]);
add_block('simulink/Signal Routing/Manual Switch',[model '/MV2'],'Position',[80 160 110 205]);

% ---- planta (balanco de massa) ----
add_block('simulink/Math Operations/Gain',[model '/qin'], 'Gain','1','Position',[160 48 190 78]);
add_block('simulink/Math Operations/Gain',[model '/qout'],'Gain','1','Position',[160 168 190 198]);
add_block('simulink/Math Operations/Sum',[model '/netflow'],'Inputs','+-','Position',[240 98 265 148]);
add_block('simulink/Discrete/Discrete-Time Integrator',[model '/Tank'], ...
    'gainval','1','SampleTime',num2str(Ts), ...
    'IntegratorMethod','Integration: Forward Euler', ...
    'LimitOutput','on','UpperSaturationLimit','100','LowerSaturationLimit','0', ...
    'InitialCondition','50','Position',[310 103 370 143]);

% ---- saidas ----
add_block('simulink/Sinks/Scope',[model '/Level Scope'],'Position',[440 70 470 100]);
add_block('simulink/Sinks/To Workspace',[model '/level_out'], ...
    'VariableName','level','SaveFormat','Timeseries','Position',[440 110 500 140]);

% ---- escalonamento do sensor: nivel(%) -> bruto (1200..7000) p/ o OpenPLC ----
add_block('simulink/Math Operations/Gain',[model '/sens_gain'],'Gain','22','Position',[440 165 480 195]);
add_block('simulink/Math Operations/Bias',[model '/sens_bias'],'Bias','4800','Position',[510 165 550 195]);
add_block('simulink/Sinks/Display',[model '/raw_level'],'Position',[590 163 650 197]);

% ---- ligacoes ----
add_line(model,'MV1_on/1','MV1/1','autorouting','on');
add_line(model,'MV1_off/1','MV1/2','autorouting','on');
add_line(model,'MV2_on/1','MV2/1','autorouting','on');
add_line(model,'MV2_off/1','MV2/2','autorouting','on');
add_line(model,'MV1/1','qin/1','autorouting','on');
add_line(model,'MV2/1','qout/1','autorouting','on');
add_line(model,'qin/1','netflow/1','autorouting','on');
add_line(model,'qout/1','netflow/2','autorouting','on');
add_line(model,'netflow/1','Tank/1','autorouting','on');
add_line(model,'Tank/1','Level Scope/1','autorouting','on');
add_line(model,'Tank/1','level_out/1','autorouting','on');
add_line(model,'Tank/1','sens_gain/1','autorouting','on');
add_line(model,'sens_gain/1','sens_bias/1','autorouting','on');
add_line(model,'sens_bias/1','raw_level/1','autorouting','on');

% ---- solver + pacing (para flipar as valvulas ao vivo) ----
set_param(model,'Solver','FixedStepDiscrete','FixedStep',num2str(Ts),'StopTime',num2str(Tstop));
set_param(model,'EnablePacing','on','PacingRate','10');

save_system(model);
fprintf(['Modelo %s.slx montado (planta + I/O, modo teste).\n' ...
         'Rode, e flipe MV1/MV2 com dois cliques para encher/drenar.\n'], model);

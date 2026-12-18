function animate_tank3d(level, mv1, mv2, varargin)
%% animate_tank3d  Animacao 3D do tanque em MATLAB puro (sem toolbox).
% Desenha o tanque, a coluna de agua (dirigida pelo nivel), as valvulas
% MV1/MV2 (cor por estado), os limites 20 e 80, e o transbordamento quando
% o nivel passa de 80. Funciona em qualquer versao do MATLAB, inclusive onde
% o VR Sink foi removido.
%
% Uso:
%   animate_tank3d                      % roda um demo (ciclo normal + LLB)
%   animate_tank3d(level, mv1, mv2)     % usa seus dados da simulacao
%   animate_tank3d(level, mv1, mv2, 'Save','tanque.mp4')   % exporta video
%
% level : vetor do nivel em % (0..100). mv1, mv2 : vetores 0/1 das valvulas.

% ----- demo se chamado sem dados -----
if nargin == 0
    [level, mv1, mv2] = demo_profile();
end
level = level(:); mv1 = mv1(:); mv2 = mv2(:);
N = numel(level);

% opcoes
save_file = '';
for k = 1:2:numel(varargin)
    if strcmpi(varargin{k},'Save'), save_file = varargin{k+1}; end
end

% ----- geometria base -----
Htank = 10;            % altura do mundo = nivel 100%
[Xt,Yt,Zt] = cylinder(3.0, 48);     % tanque
[Xw,Yw,Zw] = cylinder(2.9, 48);     % agua (sera escalada em Z)

fig = figure('Color','w','Position',[120 80 620 680]);
ax = axes('Parent',fig); hold(ax,'on');

% tanque transparente
surf(ax, Xt,Yt,Zt*Htank, 'FaceColor',[0.60 0.66 0.72],'FaceAlpha',0.12, ...
     'EdgeColor',[0.6 0.6 0.65],'EdgeAlpha',0.25);
% chao
th = linspace(0,2*pi,48);
fill3(ax, 3.2*cos(th), 3.2*sin(th), zeros(size(th)), [0.85 0.85 0.88], ...
      'EdgeColor','none','FaceAlpha',0.5);

% agua (handle atualizado a cada frame)
H0 = max(level(1)/100*Htank, 1e-3);
hw = surf(ax, Xw,Yw,Zw*H0, 'FaceColor',[0.31 0.61 0.85],'FaceAlpha',0.92, ...
          'EdgeColor','none');

% limites 20 e 80 (aneis vermelhos)
for lv = [20 80]
    z = lv/100*Htank;
    plot3(ax, 3.06*cos(th), 3.06*sin(th), z*ones(size(th)),'-','Color',[0.70 0.23 0.23],'LineWidth',2);
    text(ax, 3.3, 0, z, sprintf('%d',lv),'Color',[0.70 0.23 0.23],'FontSize',11);
end

% valvulas + canos
plot3(ax, [-4.6 -3.2],[0 0],[9 9],'-','Color',[0.5 0.5 0.5],'LineWidth',4);   % cano MV1
plot3(ax, [3.2 4.6],[0 0],[1 1],'-','Color',[0.5 0.5 0.5],'LineWidth',4);      % cano MV2
h1 = plot3(ax,-3.2,0,9,'s','MarkerSize',16,'MarkerEdgeColor','k','MarkerFaceColor',[0.7 0.7 0.7]);
h2 = plot3(ax, 3.2,0,1,'s','MarkerSize',16,'MarkerEdgeColor','k','MarkerFaceColor',[0.7 0.7 0.7]);
text(ax,-5.6,0,9.4,'MV1','Color',[0.2 0.6 0.3],'FontSize',11);
text(ax, 4.8,0,1.3,'MV2','Color',[0.4 0.4 0.4],'FontSize',11);

% spill (transbordamento) - handle escondido no inicio
hspill = fill3(ax, 3.0*cos(th), 3.0*sin(th), (Htank+0.3)*ones(size(th)), ...
               [0.31 0.61 0.85],'EdgeColor','none','FaceAlpha',0,'Visible','off');

axis(ax,'equal'); axis(ax,'off');
xlim(ax,[-6 6]); ylim(ax,[-6 6]); zlim(ax,[0 12.5]);
view(ax, -37, 14); camproj(ax,'perspective');
ht = title(ax,'','FontSize',13,'FontWeight','bold');

% ----- video opcional -----
writer = [];
if ~isempty(save_file)
    writer = VideoWriter(save_file,'MPEG-4'); writer.FrameRate = 20;
    open(writer);
end

green = [0.0 0.70 0.20]; grey = [0.7 0.7 0.7];
step = max(1, ceil(N/200));
for k = 1:step:N
    H = level(k)/100*Htank;
    set(hw,'ZData',Zw*max(H,1e-3));
    set(h1,'MarkerFaceColor', tern(mv1(k)>0.5, green, grey));
    set(h2,'MarkerFaceColor', tern(mv2(k)>0.5, green, grey));
    if level(k) > 80 + 1e-6
        viol = (level(k) >= 100);
        set(ht,'String',sprintf('nivel %.0f%%   —   S01 VIOLADA', level(k)), ...
               'Color',[0.70 0.23 0.23]);
        set(hspill,'Visible', tern(viol,'on','off'), 'FaceAlpha', tern(viol,0.7,0));
    else
        set(ht,'String',sprintf('nivel %.0f%%   (operacao normal)', level(k)), ...
               'Color',[0.15 0.15 0.15]);
        set(hspill,'Visible','off');
    end
    drawnow; pause(0.2);
    if ~isempty(writer), writeVideo(writer, getframe(fig)); end
end
if ~isempty(writer), close(writer); fprintf('Video salvo em %s\n', save_file); end
end

% ----- utilitarios -----
function y = tern(c,a,b)
    if c, y = a; else, y = b; end
end

function [level, mv1, mv2] = demo_profile()
% gera um perfil: ciclo normal 20<->80, e apos o gatilho a leitura e forjada
% (controlador ve vazio e enche) -> transbordamento.
    qin = 1; qout = 1; Hhi = 80; Hlo = 20;
    N = 360; trigger = 240;        % LLB arma no scan 240
    level = zeros(1,N); mv1 = zeros(1,N); mv2 = zeros(1,N);
    L = 50; phase = 1;             % 1 FILL, 2 DRAIN
    for k = 1:N
        if k < trigger
            if phase==1 && L>=Hhi, phase=2; elseif phase==2 && L<=Hlo, phase=1; end
            if phase==1, u1=1; u2=0; else, u1=0; u2=1; end
        else
            % leitura forjada = 0 -> controlador acha que esta vazio -> enche
            u1=1; u2=0;
        end
        L = min(max(L + qin*u1 - qout*u2, 0), 100);
        level(k)=L; mv1(k)=u1; mv2(k)=u2;
    end
end

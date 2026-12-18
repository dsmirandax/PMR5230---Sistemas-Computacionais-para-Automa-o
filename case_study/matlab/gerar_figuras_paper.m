%% Physical impact evaluation -- offline processing
% Run in the directory containing out_golden.mat and out_attack.mat.
% Does not clear the workspace or start either simulator.
% Typography: Times; ticks/legends 8 pt, axis labels/panel titles 9 pt.
clc;
paper_main();

function paper_main()
G = load('out_golden.mat','out_golden');
A = load('out_attack.mat','out_attack');
g = extract_run(G.out_golden); a = extract_run(A.out_attack);
P = 'figuras_paper'; if ~exist(P,'dir'), mkdir(P); end
C.blue = [0.133 0.357 0.565]; C.red = [0.710 0.180 0.204];
C.in = [0.15 0.46 0.41]; C.out = [0.32 0.32 0.32];
C.gray = [0.48 0.48 0.48]; C.band = [0.92 0.95 0.97];
lo=20; hi=80; tol=1e-6;
T=[min(g.t(1),a.t(1)),max(g.t(end),a.t(end))];
% Operational comparison requires matched observation windows.
assert(abs(g.t(1)-a.t(1))<1e-6 && abs(g.t(end)-a.t(end))<1e-6, ...
    'Runs have different time windows. Verify the saved simulations.');
if abs(g.L(1)-a.L(1))>tol, warning('Initial levels differ.'); end
% Sustained level separation, NOT the internal LLB trigger time.
% Explicit analysis choices: >5 percentage points for >= 2 seconds.
threshold=5; persistence=2;
ta=unique([g.t; a.t]);
d=abs(interp1(g.t,g.L,ta)-interp1(a.t,a.L,ta));
idx=find(d>threshold); td=NaN;
if ~isempty(idx)
    s=[1;find(diff(idx)>1)+1]; e=[s(2:end)-1;numel(idx)];
    j=find(ta(idx(e))-ta(idx(s))>=persistence,1);
    if ~isempty(j), td=ta(idx(s(j))); end
end
fprintf('Sustained divergence onset (observational): %.3f s\n',td);
% Individual plots with identical dimensions and axes.
individual(g,C.blue,'-',C,T,lo,hi,NaN,P,'fig01_golden_model');
individual(a,C.red,'--',C,T,lo,hi,td,P,'fig02_modified_model');
[f,ax]=single_axes(2.35); band(ax,T,lo,hi,C);
[h1,h2]=pair(ax,g.t,g.L,a.t,a.L,C);
mark(ax,td); ylim(ax,[0 105]); yticks(ax,0:20:100);
xlim(ax,T); xlabel(ax,'Time (s)'); ylabel(ax,'Tank level (%)');
leg(ax,[h1 h2],{'Golden Model','Modified Model'});
finish(f,P,'fig03_model_comparison');
% Metrics: entire observed window and common post-startup window.
mg=metrics(g,lo,hi,tol); ma=metrics(a,lo,hi,tol);
ig=find(g.L>=lo & g.L<=hi,1); ia=find(a.L>=lo & a.L<=hi,1);
start=NaN;
if ~isempty(ig) && ~isempty(ia), start=max(g.t(ig),a.t(ia)); end
if isfinite(start) && start<T(2)
    pg=metrics(crop_run(g,start),lo,hi,tol);
    pa=metrics(crop_run(a,start),lo,hi,tol);
else
    pg=nan(size(mg)); pa=pg;
    warning('No common post-startup interval available.');
end
fprintf('Common post-startup window begins at %.3f s\n',start);
% Bars for full interval and post-startup, using measured values.
[f,ax]=single_axes(2.35);
vals=[100-mg(5),mg(5);100-ma(5),ma(5)];
b=bar(ax,vals,'stacked','BarWidth',0.48);
b(1).FaceColor=C.blue; b(2).FaceColor=C.red;
for j=1:2, b(j).EdgeColor='none'; end
for i=1:2
    base=0;
    for j=1:2
        v=vals(i,j);
        if v>=5
            text(ax,i,base+v/2,sprintf('%.1f%%',v),'Color','k', ...
                'BackgroundColor','w','Margin',0.5,'HorizontalAlignment','center','FontName','Times','FontSize',8);
        elseif v>0
            text(ax,i+0.26,base+v/2,sprintf('%.1f%%',v),'Color','k','FontName','Times','FontSize',8);
        end
        base=base+v;
    end
end
xticks(ax,[1 2]); xticklabels(ax,{'Golden Model','Modified Model'});
xlim(ax,[0.45 2.55]); ylim(ax,[0 100]); yticks(ax,0:20:100);
ylabel(ax,'Simulation time (%)'); ax.XGrid='off';
leg(ax,b,{'Within limits','Outside limits'}); finish(f,P,'fig04_operational_limits');
% Upper-limit excess and cumulative excess.
Eg=max(g.L-hi,0); Ea=max(a.L-hi,0);
[f,ax]=single_axes(2.35); [h1,h2]=pair(ax,g.t,Eg,a.t,Ea,C);
mark(ax,td); xlim(ax,T); ylim(ax,[0 max(22,1.05*max([Eg;Ea]))]);
xlabel(ax,'Time (s)'); ylabel(ax,'Upper-limit excess (p.p.)');
leg(ax,[h1 h2],{'Golden Model','Modified Model'}); finish(f,P,'fig05_upper_limit_violation');
[f,ax]=single_axes(2.35);
[h1,h2]=pair(ax,g.t,cumtrapz(g.t,Eg),a.t,cumtrapz(a.t,Ea),C);
mark(ax,td); xlim(ax,T); xlabel(ax,'Time (s)'); ylabel(ax,'Cumulative excess (p.p. s)');
leg(ax,[h1 h2],{'Golden Model','Modified Model'}); finish(f,P,'fig06_cumulative_violation');
% Zoom uses the observed divergence only; no assumed event time.
if isfinite(td)
    Z=[max(T(1),td-20),min(T(2),td+40)];
    [f,ax]=single_axes(2.35); band(ax,Z,lo,hi,C);
    [h1,h2]=pair(ax,g.t,g.L,a.t,a.L,C); mark(ax,td);
    ylim(ax,[0 105]); yticks(ax,0:20:100); xlim(ax,Z);
    xlabel(ax,'Time (s)'); ylabel(ax,'Tank level (%)');
    leg(ax,[h1 h2],{'Golden Model','Modified Model'});
    finish(f,P,'fig07_behavioral_divergence');
else
    warning('No sustained divergence detected; zoom not generated.');
end
% Time accumulated at model saturation, using left sample hold.
[f,ax]=single_axes(2.35);
[h1,h2]=pair(ax,g.t,cumduration(g.t,g.L>=100-tol), ...
    a.t,cumduration(a.t,a.L>=100-tol),C);
mark(ax,td); xlim(ax,T); xlabel(ax,'Time (s)'); ylabel(ax,'Cumulative saturation (s)');
leg(ax,[h1 h2],{'Golden Model','Modified Model'}); finish(f,P,'fig08_cumulative_saturation');
% Export exact data and metrics (no rounding in CSV).
Metric={'Maximum tank level (%)';'Minimum tank level (%)';'Time-weighted mean level (%)'; ...
    'Time outside limits (s)';'Time outside limits (%)';'Time at upper saturation (s)'; ...
    'Maximum upper-limit excess (p.p.)';'MV1 transitions';'MV2 transitions'; ...
    'Cumulative upper-limit excess (p.p. s)';'Time above upper limit (s)';'Time below lower limit (s)'};
Full=table(Metric,mg,ma,'VariableNames',{'Metric','Golden_Model','Modified_Model'});
Post=table(Metric,pg,pa,'VariableNames',{'Metric','Golden_Model','Modified_Model'});
disp(Full); disp(Post);
writetable(Full,fullfile(P,'experimental_metrics.csv'));
writetable(Post,fullfile(P,'experimental_metrics_post_startup.csv'));
writetable(run_table(g),fullfile(P,'golden_data.csv'));
writetable(run_table(a),fullfile(P,'modified_data.csv'));
Metadata=table(threshold,persistence,td,start,tol,'VariableNames', ...
    {'DivergenceThreshold_pp','Persistence_s','ObservedDivergence_s','PostStartupStart_s','NumericalTolerance'});
writetable(Metadata,fullfile(P,'analysis_parameters.csv'));
fprintf('Output directory: %s\n',fullfile(pwd,P));
end

function r=extract_run(o)
[t,i]=unique(double(o.level.Time(:)),'last'); L=double(o.level.Data(:));
r.t=t; r.L=L(i);
assert(numel(t)>1 && all(isfinite(t)) && all(isfinite(r.L)),'Invalid tank data.');
r.v1=valve(o,'MV1',t); r.v2=valve(o,'MV2',t);
end
function v=valve(o,name,t)
s=o.logsout.getElement(name).Values;
[x,i]=unique(double(s.Time(:)),'last'); y=double(s.Data(:)); y=y(i);
assert(all(isfinite(y)) && all(ismember(y,[0 1])),'Invalid valve state.');
assert(~isempty(x) && x(1)<=t(1)+1e-6,'Missing initial valve sample.');
if numel(x)==1, v=repmat(y(1),size(t)); else, v=interp1(x,y,t,'previous','extrap'); end
end
function r=crop_run(r,start)
k=r.t>=start; r.t=r.t(k); r.L=r.L(k); r.v1=r.v1(k); r.v2=r.v2(k);
end
function v=cumduration(t,flag)
v=[0;cumsum(diff(t).*double(flag(1:end-1)))];
end
function m=metrics(r,lo,hi,tol)
t=r.t; L=r.L; duration=t(end)-t(1);
if duration<=0, m=nan(12,1); return; end
above=cumduration(t,L>hi+tol); below=cumduration(t,L<lo-tol);
sat=cumduration(t,L>=100-tol); outside=above(end)+below(end);
m=[max(L);min(L);trapz(t,L)/duration;outside;100*outside/duration; ...
    sat(end);max(max(L-hi,0));sum(diff(r.v1)~=0);sum(diff(r.v2)~=0); ...
    trapz(t,max(L-hi,0));above(end);below(end)];
end
function t=run_table(r)
t=table(r.t,r.L,r.v1,r.v2,'VariableNames',{'Time','Tank_Level','MV1','MV2'});
end
function f=newfig(h)
f=figure('Color','w','Units','inches','Position',[1 1 3.5 h],'InvertHardcopy','off');
end
function [f,ax]=single_axes(h)
f=newfig(h); ax=axes(f,'Position',[0.17 0.19 0.79 0.62]); style(ax); hold(ax,'on');
end
function style(ax)
set(ax,'Color','w','XColor','k','YColor','k','FontName','Times', ...
    'FontSize',8,'LabelFontSizeMultiplier',1.125,'TitleFontSizeMultiplier',1.125,'LineWidth',0.6,'GridColor',[0.6 0.6 0.6],'GridAlpha',0.18, ...
    'TickDir','out','Layer','top','Box','on');
ax.XLabel.Color='k'; ax.YLabel.Color='k'; ax.Title.Color='k';
ax.XLabel.FontName='Times'; ax.YLabel.FontName='Times'; ax.Title.FontName='Times';
grid(ax,'on');
end
function band(ax,T,lo,hi,C)
patch(ax,[T(1) T(2) T(2) T(1)],[lo lo hi hi],C.band, ...
    'EdgeColor','none','HandleVisibility','off');
yline(ax,lo,':','Color',C.gray,'HandleVisibility','off');
yline(ax,hi,':','Color',C.gray,'HandleVisibility','off');
end
function [h1,h2]=pair(ax,tg,g,ta,a,C)
h1=plot(ax,tg,g,'-','Color',C.blue,'LineWidth',1.4);
h2=plot(ax,ta,a,'--','Color',C.red,'LineWidth',1.4);
end
function mark(ax,td)
if isfinite(td), xline(ax,td,'-.','Color',[0.35 0.35 0.35], ...
        'LineWidth',0.8,'HandleVisibility','off'); end
end
function leg(ax,h,names)
l=legend(ax,h,names,'Location','northoutside','Orientation','horizontal', ...
    'Color','w','TextColor','k','Box','off','FontName','Times','FontSize',8);
l.AutoUpdate='off';
end

function individual(r,col,ls,C,T,lo,hi,td,P,name)

    % Dimensoes da figura (polegadas)
    f = newfig(3.20);

    %% Painel (a) - Tank level

    ax1 = axes(f, ...
        'Position',[0.17 0.54 0.79 0.37]);

    style(ax1);
    hold(ax1,'on');

    band(ax1,T,lo,hi,C);

    plot(ax1,r.t,r.L,ls, ...
        'Color',col, ...
        'LineWidth',1.4);

    mark(ax1,td);

    ylim(ax1,[0 105]);
    yticks(ax1,0:20:100);
    xlim(ax1,T);

    ylabel(ax1,'Tank level (%)');

    title(ax1,'(a) Tank level', ...
        'FontWeight','normal', ...
        'FontName','Times', ...
        'FontSize',9);

    ax1.XTickLabel = [];

    %% Painel (b) - Valve actuation

    ax2 = axes(f, ...
        'Position',[0.17 0.15 0.79 0.20]);

    style(ax2);
    hold(ax2,'on');

    h1 = stairs(ax2,r.t,r.v1,'-', ...
        'Color',C.in, ...
        'LineWidth',1.3);

    h2 = stairs(ax2,r.t,r.v2,'--', ...
        'Color',C.out, ...
        'LineWidth',1.3);

    mark(ax2,td);

    ylim(ax2,[-0.15 1.15]);
    yticks(ax2,[0 1]);
    yticklabels(ax2,{'OFF','ON'});

    xlim(ax2,T);

    xlabel(ax2,'Time (s)');
    ylabel(ax2,'Valve state');

    %% Titulo do painel inferior

    text(ax2,0.5,1.70, ...
        '(b) Valve actuation', ...
        'Units','normalized', ...
        'HorizontalAlignment','center', ...
        'VerticalAlignment','middle', ...
        'FontName','Times', ...
        'FontSize',9, ...
        'FontWeight','normal', ...
        'Color','k');

    %% Legenda horizontal

    l = legend(ax2,[h1 h2], ...
        {'MV1 (inlet)','MV2 (outlet)'}, ...
        'Orientation','horizontal', ...
        'Color','w', ...
        'TextColor','k', ...
        'Box','off', ...
        'FontName','Times', ...
        'FontSize',8);

    l.Units = 'normalized';

    l.Position = [0.25 0.385 0.60 0.055];

    l.AutoUpdate = 'off';

    %% Sincronizar eixos temporais

    linkaxes([ax1 ax2],'x');

    %% Exportar figura

    drawnow;
    finish(f,P,name);

end

function finish(f,P,name)
drawnow;
exportgraphics(f,fullfile(P,[name '.pdf']),'ContentType','vector','BackgroundColor','white');
exportgraphics(f,fullfile(P,[name '.png']),'Resolution',600,'BackgroundColor','white');
savefig(f,fullfile(P,[name '.fig']));
end

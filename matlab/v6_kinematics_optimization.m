
clear; clc; close all;

%% 1. Design Constraints
a = 40;              
RPM = 1500;          
omega = RPM * (2*pi/60);
theta = linspace(0, 2*pi, 360);
t = theta / omega;
dt = t(2) - t(1);

b_range = 100:2:200; 
peak_jerk = zeros(size(b_range));

%% 2. Optimization Loop
for j = 1:length(b_range)
    b_test = b_range(j);
    
    y = a*cos(theta) + sqrt(b_test^2 - (a*sin(theta)).^2);
    
    v = gradient(y, dt);
    accel = gradient(v, dt);
    jerk = gradient(accel, dt);
    
    peak_jerk(j) = max(abs(jerk));
end

[min_jerk_val, idx] = min(peak_jerk);
b_opt = b_range(idx);

%% 3. Optimized Design
y_opt = a*cos(theta) + sqrt(b_opt^2 - (a*sin(theta)).^2);
v_opt = gradient(y_opt, dt);
accel_opt = gradient(v_opt, dt);
jerk_opt = gradient(accel_opt, dt);

T_peak_Nm = 262.213; 
Power_peak = T_peak_Nm * omega;
F_piston = Power_peak ./ (abs(v_opt)/1000);
F_piston(F_piston > 500000) = NaN;

%% 4. BASELINE DESIGN (146 mm)
b_old = 146;

y_old = a*cos(theta) + sqrt(b_old^2 - (a*sin(theta)).^2);
v_old = gradient(y_old, dt);
accel_old = gradient(v_old, dt);
jerk_old = gradient(accel_old, dt);

F_piston_old = Power_peak ./ (abs(v_old)/1000);
F_piston_old(F_piston_old > 500000) = NaN;

%% 5. REMOVE NUMERICAL SPIKES 
jerk_old_clean = jerk_old(6:end-5);
jerk_new_clean = jerk_opt(6:end-5);

%% 6. METRICS

% Peak jerk (cleaned)
peak_old = max(abs(jerk_old_clean));
peak_new = max(abs(jerk_new_clean));

% RMS jerk (BEST metric)
rms_old = sqrt(mean(jerk_old.^2));
rms_new = sqrt(mean(jerk_opt.^2));

% Total jerk (smoothness)
J_total_old = trapz(t, abs(jerk_old));
J_total_new = trapz(t, abs(jerk_opt));

%% 7. SIDE THRUST FORCE

sin_phi_old = (a/b_old) * sin(theta);
phi_old = asin(sin_phi_old);
F_side_old = F_piston_old .* tan(phi_old);

sin_phi_new = (a/b_opt) * sin(theta);
phi_new = asin(sin_phi_new);
F_side_new = F_piston .* tan(phi_new);

peak_side_old = max(abs(F_side_old), [], 'omitnan');
peak_side_new = max(abs(F_side_new), [], 'omitnan');

%% 8. PLOTS

% Optimization
figure;
plot(b_range, peak_jerk/1e6, 'LineWidth', 2); hold on;
plot(b_opt, min_jerk_val/1e6, 'ro', 'MarkerSize', 10);
title(['Optimization: Best Rod Length = ', num2str(b_opt), ' mm']);
xlabel('Rod Length (mm)');
ylabel('Peak Jerk (10^6 mm/s^3)');
grid on;

% Kinematics
figure;
subplot(2,2,1); plot(rad2deg(theta), y_opt); title('Position'); grid on;
subplot(2,2,2); plot(rad2deg(theta), v_opt); title('Velocity'); grid on;
subplot(2,2,3); plot(rad2deg(theta), accel_opt/1000); title('Acceleration'); grid on;
subplot(2,2,4); plot(rad2deg(theta), jerk_opt/1000); title('Jerk'); grid on;

% Comparison
figure;

subplot(1,3,1)
bar([peak_old, peak_new]/1e6)
set(gca,'XTickLabel',{'Old','Optimized'});
title('Peak Jerk (Cleaned)');
ylabel('10^6 mm/s^3'); grid on;

subplot(1,3,2)
bar([rms_old, rms_new]/1e6)
set(gca,'XTickLabel',{'Old','Optimized'});
title('RMS Jerk');
ylabel('10^6 mm/s^3'); grid on;

subplot(1,3,3)
bar([peak_side_old, peak_side_new]/1000)
set(gca,'XTickLabel',{'Old','Optimized'});
title('Side Thrust');
ylabel('kN'); grid on;
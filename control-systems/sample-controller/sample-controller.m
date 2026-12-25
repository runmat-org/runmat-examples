% The loop with K = 0.5, discretized with a zero-order hold at two sample times through the
% eigendecomposition of its state matrix
s = tf('s');
G = 5/(s*(s + 1)*(s + 5));               % the loop with K = 0.5
A = [0 1 0; 0 0 1; 0 -5 -6]; B = [0; 0; 1]; C = [5 0 0];     % controllable form of G
[Vec, L] = eig(A);
lam = diag(L);

Gd = cell(1, 2);
Tss = [0.1 0.5];
for j = 1:2
    Ts = Tss(j);
    phi = Ts*ones(size(lam));
    nz = abs(lam) > 1e-12;
    phi(nz) = (exp(lam(nz)*Ts) - 1) ./ lam(nz);
    Ad = real(Vec*diag(exp(lam*Ts))/Vec);
    Bd = real(Vec*diag(phi)/Vec*B);
    den = 1; numer = 1;
    e1 = eig(Ad); e2 = eig(Ad - Bd*C);
    for q = 1:3
        den = conv(den, [1 -e1(q)]);
        numer = conv(numer, [1 -e2(q)]);
    end
    Gd{j} = tf(real(numer - den), real(den), Ts);
    S = stepinfo(feedback(Gd{j}, 1));
    fprintf('Ts = %.1f s: overshoot %.0f%%, settling %.1f s\n', Ts, S.Overshoot, S.SettlingTime);
end
S = stepinfo(feedback(G, 1));
fprintf('Continuous:  overshoot %.0f%%, settling %.1f s\n', S.Overshoot, S.SettlingTime);

step(feedback(G, 1), feedback(Gd{1}, 1), feedback(Gd{2}, 1), 25);
legend('continuous', 'Ts = 0.1 s', 'Ts = 0.5 s');
title('Step response, continuous and sampled');
grid on;

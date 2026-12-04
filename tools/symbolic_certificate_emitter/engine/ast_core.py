"""
Core Symbolic AST, Dipolar Algebra (j^2 = 1), Symbolic Differentiation,
and Zero-NaN Numerical Evaluation Engine (Pure Python, 0 dependencies).
"""
import math


class Expr:
    def __add__(self, o): return Add(self, _wrap(o))
    def __radd__(self, o): return Add(_wrap(o), self)
    def __sub__(self, o): return Sub(self, _wrap(o))
    def __rsub__(self, o): return Sub(_wrap(o), self)
    def __mul__(self, o): return Mul(self, _wrap(o))
    def __rmul__(self, o): return Mul(_wrap(o), self)
    def __truediv__(self, o): return Div(self, _wrap(o))
    def __rtruediv__(self, o): return Div(_wrap(o), self)
    def __pow__(self, o): return Pow(self, _wrap(o))
    def __neg__(self): return Neg(self)

    def eval(self, env): raise NotImplementedError
    def diff(self, var): raise NotImplementedError
    def to_lean(self): raise NotImplementedError
    def __str__(self): return self.to_lean()


def _wrap(x):
    return x if isinstance(x, Expr) else Const(float(x))


class Const(Expr):
    def __init__(self, val): self.val = float(val)
    def eval(self, env): return self.val
    def diff(self, var): return Const(0.0)
    def to_lean(self):
        if self.val == int(self.val):
            return f"({int(self.val)} : ℝ)"
        return f"({self.val} : ℝ)"


class Sym(Expr):
    def __init__(self, name): self.name = name
    def eval(self, env): return float(env[self.name])
    def diff(self, var): return Const(1.0) if self.name == var else Const(0.0)
    def to_lean(self): return self.name


class Neg(Expr):
    def __init__(self, a): self.a = a
    def eval(self, env): return -self.a.eval(env)
    def diff(self, var): return Neg(self.a.diff(var))
    def to_lean(self): return f"(-({self.a.to_lean()}))"


class Add(Expr):
    def __init__(self, a, b): self.a, self.b = a, b
    def eval(self, env): return self.a.eval(env) + self.b.eval(env)
    def diff(self, var): return Add(self.a.diff(var), self.b.diff(var))
    def to_lean(self): return f"({self.a.to_lean()} + {self.b.to_lean()})"


class Sub(Expr):
    def __init__(self, a, b): self.a, self.b = a, b
    def eval(self, env): return self.a.eval(env) - self.b.eval(env)
    def diff(self, var): return Sub(self.a.diff(var), self.b.diff(var))
    def to_lean(self): return f"({self.a.to_lean()} - {self.b.to_lean()})"


class Mul(Expr):
    def __init__(self, a, b): self.a, self.b = a, b
    def eval(self, env): return self.a.eval(env) * self.b.eval(env)
    def diff(self, var): return Add(Mul(self.a.diff(var), self.b), Mul(self.a, self.b.diff(var)))
    def to_lean(self): return f"({self.a.to_lean()} * {self.b.to_lean()})"


class Div(Expr):
    def __init__(self, a, b): self.a, self.b = a, b
    def eval(self, env): return self.a.eval(env) / self.b.eval(env)
    def diff(self, var):
        num = Sub(Mul(self.a.diff(var), self.b), Mul(self.a, self.b.diff(var)))
        return Div(num, Pow(self.b, Const(2)))
    def to_lean(self): return f"({self.a.to_lean()} / {self.b.to_lean()})"


class Pow(Expr):
    def __init__(self, a, n): self.a, self.n = a, n
    def eval(self, env): return self.a.eval(env) ** self.n.eval(env)
    def diff(self, var):
        if isinstance(self.n, Const):
            k = self.n.val
            return Mul(Mul(Const(k), Pow(self.a, Const(k - 1))), self.a.diff(var))
        raise NotImplementedError("General exponent diff")
    def to_lean(self):
        if isinstance(self.n, Const) and self.n.val == int(self.n.val) and self.n.val >= 0:
            return f"({self.a.to_lean()} ^ {int(self.n.val)})"
        return f"({self.a.to_lean()} ^ {self.n.to_lean()})"


class DipolarInv(Expr):
    """Regularized dipolar inverse x / (x^2 + eps^2) — zero NaN/Inf everywhere."""
    def __init__(self, x, eps): self.x, self.eps = x, eps
    def eval(self, env):
        xv, ev = self.x.eval(env), self.eps.eval(env)
        return xv / (xv * xv + ev * ev)
    def diff(self, var):
        # Exact derivative: (eps^2 - x^2) / (x^2 + eps^2)^2 * dx
        num = Sub(Pow(self.eps, Const(2)), Pow(self.x, Const(2)))
        den = Pow(Add(Pow(self.x, Const(2)), Pow(self.eps, Const(2))), Const(2))
        return Mul(Div(num, den), self.x.diff(var))
    def to_lean(self):
        return f"({self.x.to_lean()} / ({self.x.to_lean()} ^ 2 + {self.eps.to_lean()} ^ 2))"


class DipolarLog(Expr):
    """Regularized dipolar log (1/2) * ln(x^2 + eps^2) — exact derivative is DipolarInv!"""
    def __init__(self, x, eps): self.x, self.eps = x, eps
    def eval(self, env):
        xv, ev = self.x.eval(env), self.eps.eval(env)
        return 0.5 * math.log(xv * xv + ev * ev)
    def diff(self, var):
        return Mul(DipolarInv(self.x, self.eps), self.x.diff(var))
    def to_lean(self):
        return f"((1 / 2 : ℝ) * Real.log ({self.x.to_lean()} ^ 2 + {self.eps.to_lean()} ^ 2))"


class SplitComplexSym:
    """Symbolic split-complex number a + b*j with j^2 = 1."""
    def __init__(self, re, hyp):
        self.re, self.hyp = _wrap(re), _wrap(hyp)
    def __mul__(self, o):
        return SplitComplexSym(self.re * o.re + self.hyp * o.hyp,
                               self.re * o.hyp + self.hyp * o.re)
    def conj(self):
        return SplitComplexSym(self.re, -self.hyp)
    def hnorm(self):
        return (self.re ** 2) - (self.hyp ** 2)


def verify_identity_numerically(lhs: Expr, rhs: Expr, var_names, samples=25, tol=1e-9):
    """Multi-point zero-NaN numerical oracle before sending candidate to Lean 4."""
    test_vals = [-3.7, -1.2, -0.3, 0.0, 0.25, 0.7, 1.5, 4.2]
    for s in range(samples):
        env = {}
        for i, v in enumerate(var_names):
            if v in ("eps", "ε", "nu", "ν"):
                env[v] = 0.05 + 0.13 * ((s + i) % 7 + 1)
            else:
                env[v] = test_vals[(s + 3 * i) % len(test_vals)]
        lv, rv = lhs.eval(env), rhs.eval(env)
        if math.isnan(lv) or math.isnan(rv) or math.isinf(lv) or math.isinf(rv):
            return False, float("inf")
        if abs(lv - rv) > tol * max(1.0, abs(lv), abs(rv)):
            return False, abs(lv - rv)
    return True, 0.0

import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { Eye, EyeOff, Shield } from 'lucide-react';
import { useAuth } from '../contexts/AuthContext';
import { Input } from '../components/ui/Input';
import { Button } from '../components/ui/Button';
import { Alert } from '../components/ui/Alert';

export const Login: React.FC = () => {
  const [mode, setMode] = useState<'login' | 'register'>('login');
  const [name, setName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [isLoading, setIsLoading] = useState(false);

  const { login, register } = useAuth();
  const navigate = useNavigate();

  const switchMode = (nextMode: 'login' | 'register') => {
    setMode(nextMode);
    setError(null);
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    const trimmedName = name.trim();
    const trimmedEmail = email.trim();

    if (mode === 'register' && (trimmedName.length < 2 || trimmedName.length > 100)) {
      setError('Please enter your full name (2 to 100 characters).');
      return;
    }
    if (!trimmedEmail || !password) {
      setError('Please provide both email and password.');
      return;
    }
    if (mode === 'register' && (password.length < 6 || password.length > 64)) {
      setError('Password must be between 6 and 64 characters.');
      return;
    }

    setError(null);
    setIsLoading(true);

    try {
      if (mode === 'register') {
        await register(trimmedName, trimmedEmail, password);
      } else {
        await login(trimmedEmail, password);
      }
      navigate('/dashboard');
    } catch (err: any) {
      const data = err.response?.data;
      const fieldErrors = data?.fieldErrors as Record<string, string> | undefined;
      const firstFieldError = fieldErrors ? Object.values(fieldErrors)[0] : undefined;

      let message: string;
      if (firstFieldError) {
        message = firstFieldError;
      } else if (data?.message === 'Bad credentials') {
        message = 'Invalid email or password.';
      } else if (data?.message) {
        message = data.message;
      } else {
        message =
          mode === 'register'
            ? 'Registration failed. Please check your details.'
            : 'Authentication failed. Please check your credentials.';
      }
      setError(message);
    } finally {
      setIsLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-[#F4F6F8] flex items-center justify-center p-4">
      <div className="w-full max-w-4xl bg-white rounded-card shadow-card border border-[#DFE3E8] overflow-hidden grid grid-cols-1 md:grid-cols-12">
        <div className="md:col-span-7 p-8 md:p-10 flex flex-col justify-between">
          <div>
            <div className="flex items-center gap-2.5 mb-8">
              <div className="w-8 h-8 rounded bg-[#172B4D] flex items-center justify-center text-white">
                <svg
                  className="w-4 h-4"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="2.5"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                >
                  <rect x="3" y="4" width="13" height="11" rx="1.5" />
                  <rect x="8" y="9" width="13" height="11" rx="1.5" strokeOpacity="0.75" />
                </svg>
              </div>
              <div>
                <span className="font-bold text-lg text-[#17212F] tracking-tight">LedgerPay</span>
                <span className="text-[10px] uppercase font-semibold text-[#667085] ml-2 tracking-wider">
                  Enterprise
                </span>
              </div>
            </div>

            <div className="mb-6">
              <div className="inline-flex rounded bg-[#F4F6F8] p-1 border border-[#DFE3E8] mb-5">
                <button
                  type="button"
                  onClick={() => switchMode('login')}
                  className={`px-3 py-1 text-xs font-semibold rounded transition-colors ${
                    mode === 'login'
                      ? 'bg-white text-[#17212F] shadow-sm'
                      : 'text-[#667085] hover:text-[#17212F]'
                  }`}
                >
                  Sign In
                </button>
                <button
                  type="button"
                  onClick={() => switchMode('register')}
                  className={`px-3 py-1 text-xs font-semibold rounded transition-colors ${
                    mode === 'register'
                      ? 'bg-white text-[#17212F] shadow-sm'
                      : 'text-[#667085] hover:text-[#17212F]'
                  }`}
                >
                  Create Account
                </button>
              </div>

              <h2 className="text-xl font-bold text-[#17212F] tracking-tight">
                {mode === 'login' ? 'Sign in to your account' : 'Create your account'}
              </h2>
              <p className="text-xs text-[#667085] mt-1">
                {mode === 'login'
                  ? 'Access your wallet balance, transactions, and audit ledger entries.'
                  : 'Register with your email and password to open a new wallet.'}
              </p>
            </div>

            {error && (
              <Alert
                type="error"
                message={error}
                className="mb-5"
              />
            )}

            <form onSubmit={handleSubmit} className="space-y-4">
              {mode === 'register' && (
                <Input
                  label="Full Name"
                  type="text"
                  placeholder="Your full name"
                  value={name}
                  onChange={(e) => setName(e.target.value)}
                  required
                />
              )}

              <Input
                label="Email address"
                type="email"
                placeholder="you@example.com"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                required
              />

              <div className="relative">
                <Input
                  label="Password"
                  type={showPassword ? 'text' : 'password'}
                  placeholder="••••••••"
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  required
                />
                <button
                  type="button"
                  onClick={() => setShowPassword(!showPassword)}
                  className="absolute right-3 top-7 text-[#667085] hover:text-[#17212F]"
                >
                  {showPassword ? <EyeOff className="w-4 h-4" /> : <Eye className="w-4 h-4" />}
                </button>
              </div>

              <Button
                type="submit"
                variant="primary"
                size="md"
                isLoading={isLoading}
                className="w-full mt-2"
              >
                {mode === 'login' ? 'Sign In' : 'Create Account'}
              </Button>
            </form>
          </div>

          <div className="mt-8 pt-6 border-t border-[#DFE3E8]">
            <p className="text-[11px] text-[#667085]">
              {mode === 'login' ? (
                <>
                  New here?{' '}
                  <button
                    type="button"
                    onClick={() => switchMode('register')}
                    className="font-semibold text-[#172B4D] hover:underline"
                  >
                    Create an account
                  </button>{' '}
                  with your email and password.
                </>
              ) : (
                <>
                  Already have an account?{' '}
                  <button
                    type="button"
                    onClick={() => switchMode('login')}
                    className="font-semibold text-[#172B4D] hover:underline"
                  >
                    Sign in
                  </button>
                  .
                </>
              )}
            </p>
          </div>
        </div>

        <div className="hidden md:flex md:col-span-5 bg-[#172B4D] p-8 text-white flex-col justify-between border-l border-[#172B4D]">
          <div>
            <div className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded bg-white/10 text-[11px] font-medium text-slate-200 mb-6">
              <Shield className="w-3.5 h-3.5 text-[#218568]" />
              <span>Payment Infrastructure</span>
            </div>

            <h3 className="text-lg font-bold leading-snug tracking-tight mb-3">
              Guaranteed Correctness & Double-Entry Accounting
            </h3>
            <p className="text-xs text-slate-300 leading-relaxed mb-6">
              Every fund transfer executes inside an atomic PostgreSQL transaction with pessimistic locking, idempotency guarantees, and two matching debit/credit ledger records.
            </p>

            <div className="space-y-4">
              <div className="border-l-2 border-[#218568] pl-3">
                <p className="text-xs font-semibold text-white">Strict Double-Entry</p>
                <p className="text-[11px] text-slate-400 mt-0.5">
                  Debits and credits are immutable and mathematically guaranteed to balance.
                </p>
              </div>

              <div className="border-l-2 border-white/40 pl-3">
                <p className="text-xs font-semibold text-white">Idempotency Protection</p>
                <p className="text-[11px] text-slate-400 mt-0.5">
                  Client-provided idempotency keys prevent duplicate payments across retries.
                </p>
              </div>

              <div className="border-l-2 border-white/40 pl-3">
                <p className="text-xs font-semibold text-white">Concurrency Safety</p>
                <p className="text-[11px] text-slate-400 mt-0.5">
                  Deadlock-free row locking protects against race conditions and balance overdrafts.
                </p>
              </div>
            </div>
          </div>

          <div className="pt-6 border-t border-white/10 text-[11px] text-slate-400">
            Fictional internal payment ledger simulation. Not affiliated with Visa Inc.
          </div>
        </div>
      </div>
    </div>
  );
};

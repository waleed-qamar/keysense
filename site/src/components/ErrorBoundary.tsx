import { Component, type ReactNode } from 'react';

/**
 * Stops one broken component from blanking the whole site.
 *
 * React unmounts the entire tree when a render or effect throws with no
 * boundary above it — which is exactly how a one-line mistake in a scroll
 * helper produced a completely empty page. A boundary turns that into a
 * contained, reportable failure.
 */
export class ErrorBoundary extends Component<
  { children: ReactNode },
  { error: Error | null }
> {
  state: { error: Error | null } = { error: null };

  static getDerivedStateFromError(error: Error) {
    return { error };
  }

  componentDidCatch(error: Error) {
    console.error('KeySense site error:', error);
  }

  render() {
    if (!this.state.error) return this.props.children;

    return (
      <div className="flex min-h-[60vh] items-center justify-center px-6">
        <div className="max-w-md text-center">
          <h1 className="text-2xl font-semibold">Something broke on this page.</h1>
          <p className="mt-3 text-[15px] leading-relaxed text-ink-muted">
            That is a bug on our side, not yours. Reloading usually works.
          </p>
          <button
            onClick={() => window.location.reload()}
            className="press mt-7 rounded-lg bg-accent px-5 py-2.5 text-sm font-semibold text-canvas hover:bg-[#8f9dff]"
          >
            Reload
          </button>
        </div>
      </div>
    );
  }
}

import { Route, Routes } from 'react-router-dom';
import { Footer, Nav, ScrollToTop } from './components/Chrome';
import { ErrorBoundary } from './components/ErrorBoundary';
import Home from './pages/Home';
import Privacy from './pages/Privacy';
import About from './pages/About';
import Contact from './pages/Contact';

export default function App() {
  return (
    <div className="flex min-h-screen flex-col">
      <ScrollToTop />
      <Nav />
      <main className="flex-1">
        <ErrorBoundary>
        <Routes>
          <Route path="/" element={<Home />} />
          <Route path="/about" element={<About />} />
          <Route path="/privacy" element={<Privacy />} />
          <Route path="/contact" element={<Contact />} />
          {/* Anything unknown lands on the product page rather than a dead end. */}
          <Route path="*" element={<Home />} />
        </Routes>
        </ErrorBoundary>
      </main>
      <Footer />
    </div>
  );
}

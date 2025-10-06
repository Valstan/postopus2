import React from 'react';
import { BrowserRouter as Router, Routes, Route } from 'react-router-dom';
import { QueryClient, QueryClientProvider } from 'react-query';
import { Toaster } from 'react-hot-toast';

// Components
import Layout from './src/components/Layout';
import Dashboard from './src/pages/Dashboard';
import Regions from './src/pages/Regions';
import Communities from './src/pages/Communities';
import Posts from './src/pages/Posts';
import AI from './src/pages/AI';
import Monitoring from './src/pages/Monitoring';
import Settings from './src/pages/Settings';

// Styles
import './src/styles/globals.css';

// Create a client
const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      retry: 1,
      refetchOnWindowFocus: false,
    },
  },
});

function App() {
  return (
    <QueryClientProvider client={queryClient}>
      <Router>
        <div className="min-h-screen bg-gray-50">
          <Layout>
            <Routes>
              <Route path="/" element={<Dashboard />} />
              <Route path="/regions" element={<Regions />} />
              <Route path="/communities" element={<Communities />} />
              <Route path="/posts" element={<Posts />} />
              <Route path="/ai" element={<AI />} />
              <Route path="/monitoring" element={<Monitoring />} />
              <Route path="/settings" element={<Settings />} />
            </Routes>
          </Layout>
          <Toaster
            position="top-right"
            toastOptions={{
              duration: 4000,
              style: {
                background: '#363636',
                color: '#fff',
              },
            }}
          />
        </div>
      </Router>
    </QueryClientProvider>
  );
}

export default App;

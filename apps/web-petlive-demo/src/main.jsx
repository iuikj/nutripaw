import React from 'react';
import ReactDOM from 'react-dom/client';
import '@fontsource/material-icons-round/400.css';
import App from './App.jsx';
import './index.css';

document.documentElement.classList.remove('dark');

ReactDOM.createRoot(document.getElementById('root')).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>,
);

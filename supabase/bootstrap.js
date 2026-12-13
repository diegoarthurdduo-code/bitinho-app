/* Carrega a biblioteca cloud só quando o projeto Supabase está configurado. */
(function () {
  'use strict';

  var config = window.BITINHO_SUPABASE_CONFIG || {};
  var url = String(config.url || '').trim();
  var key = String(config.publishableKey || '').trim();
  var hasConfig = Boolean(url || key);
  var isComplete = Boolean(url && key);

  window.BITINHO_CLOUD_STATE = {
    configured: hasConfig,
    ready: false,
    client: null,
    error: hasConfig && !isComplete ? 'config' : ''
  };

  window.BITINHO_CLOUD_READY = new Promise(function (resolve) {
    if (!hasConfig) {
      resolve(window.BITINHO_CLOUD_STATE);
      return;
    }
    if (!isComplete) {
      resolve(window.BITINHO_CLOUD_STATE);
      return;
    }

    var script = document.createElement('script');
    script.src = 'https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.120.0';
    script.async = true;
    script.onload = function () {
      if (!window.supabase || typeof window.supabase.createClient !== 'function') {
        window.BITINHO_CLOUD_STATE.error = 'library';
        resolve(window.BITINHO_CLOUD_STATE);
        return;
      }
      try {
        window.BITINHO_CLOUD_STATE.client = window.supabase.createClient(url, key, {
          auth: { autoRefreshToken: true, persistSession: true, detectSessionInUrl: true }
        });
        window.BITINHO_CLOUD_STATE.ready = true;
      } catch (_) {
        window.BITINHO_CLOUD_STATE.error = 'client';
      }
      resolve(window.BITINHO_CLOUD_STATE);
    };
    script.onerror = function () {
      window.BITINHO_CLOUD_STATE.error = 'network';
      resolve(window.BITINHO_CLOUD_STATE);
    };
    document.head.appendChild(script);
  });
})();

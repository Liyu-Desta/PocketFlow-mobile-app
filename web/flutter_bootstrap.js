{{flutter_js}}
{{flutter_build_config}}

(function () {
  // GitHub Pages is very slow from some networks (for example in Ethiopia), so
  // the deploy workflow replaces this placeholder with a jsDelivr address for
  // the same build. The large files (main.dart.js and assets) then load from
  // jsDelivr, while this small page still comes from GitHub Pages. Local
  // builds keep the placeholder and load everything from their own folder.
  var cdn = '__ASSET_CDN__';
  var config = cdn.indexOf('__') === 0 ? {} : { entryPointBaseUrl: cdn, assetBase: cdn };
  _flutter.loader.load({ config: config });
})();

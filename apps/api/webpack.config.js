const { NxAppWebpackPlugin } = require('@nx/webpack/app-plugin');
const { join } = require('path');
const fs = require('fs');

// Custom plugin to add missing Prisma runtime dependencies to generated package.json
class PrismaPackageJsonPlugin {
  apply(compiler) {
    compiler.hooks.afterEmit.tap('PrismaPackageJsonPlugin', (compilation) => {
      const packageJsonPath = join(compilation.outputOptions.path, 'package.json');
      if (fs.existsSync(packageJsonPath)) {
        const packageJson = JSON.parse(fs.readFileSync(packageJsonPath, 'utf8'));
        // Add @prisma/client-runtime-utils which is a peer dependency needed at runtime
        if (!packageJson.dependencies['@prisma/client-runtime-utils']) {
          packageJson.dependencies['@prisma/client-runtime-utils'] = '^7.0.1';
          fs.writeFileSync(packageJsonPath, JSON.stringify(packageJson, null, 2));
        }
      }
    });
  }
}

module.exports = {
  output: {
    path: join(__dirname, '../../dist/apps/api'),
    clean: true,
    ...(process.env.NODE_ENV !== 'production' && {
      devtoolModuleFilenameTemplate: '[absolute-resource-path]',
    }),
  },
  plugins: [
    new NxAppWebpackPlugin({
      target: 'node',
      compiler: 'tsc',
      main: './src/main.ts',
      tsConfig: './tsconfig.app.json',
      assets: ['./src/assets'],
      optimization: false,
      outputHashing: 'none',
      generatePackageJson: true,
      sourceMaps: true,
    }),
    new PrismaPackageJsonPlugin(),
  ],
};




const { MongoClient } = require('mongodb');
const {
  getMongoConnectionDiagnostics,
  readBackendConfig,
  validateBackendConfig,
  validateStagingMongoTarget,
} = require('./staging_safety');

async function main() {
  const config = readBackendConfig(process.env);
  validateBackendConfig(config);

  if (config.runStartupMigrations !== 'false') {
    throw new Error('Read-only staging diagnostic requires RUN_STARTUP_MIGRATIONS=false.');
  }

  const uri = validateStagingMongoTarget(config);
  const client = new MongoClient(uri, { serverSelectionTimeoutMS: 10000 });

  try {
    await client.connect();
    const database = client.db('mmhs_staging');
    await database.command({ ping: 1 });
    await Promise.all([
      database.collection('mainPageInfo').findOne({}, { projection: { _id: 1 } }),
      database.collection('schoolnews').findOne({}, { projection: { _id: 1 } }),
    ]);
    console.log('Read-only MongoDB ping and main-page/news read checks succeeded for staging.');
  } finally {
    await client.close();
  }
}

main().catch((error) => {
  const config = readBackendConfig(process.env);
  console.error(JSON.stringify(getMongoConnectionDiagnostics(error, {
    uri: config.mongoUri,
    database: config.mongoDatabase,
  })));
  process.exitCode = 1;
});

import { MongoClient } from "mongodb";

const options = {};

// Lazy connection: only connect when the promise is first awaited (at request
// time), not at module-evaluation time. This lets `next build` succeed even
// when MONGODB_URI is absent from the build environment.
function getClientPromise() {
  if (global._mongoClientPromise) {
    return global._mongoClientPromise;
  }

  const uri = process.env.MONGODB_URI;
  if (!uri) {
    throw new Error(
      "MONGODB_URI environment variable is not set. " +
      "Add it to your .env.local or runtime environment."
    );
  }

  const client = new MongoClient(uri, options);
  global._mongoClientPromise = client.connect();
  return global._mongoClientPromise;
}

// Export a Proxy so callers can still `await clientPromise` as before,
// but the actual MongoClient connection is deferred until first use.
const clientPromise = new Proxy(
  {},
  {
    get(_target, prop) {
      return getClientPromise()[prop];
    },
  }
);

export default clientPromise;

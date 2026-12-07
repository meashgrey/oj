// The solutions read standard input through Bun's `node:fs` compatibility
// layer. There is no node_modules and no @types/bun here, so declare the two
// things they use: `readFileSync` and a Buffer that stringifies.
declare module "node:fs" {
  interface Buffer extends Uint8Array {
    toString(encoding?: string): string;
  }

  export function readFileSync(path: string | URL): Buffer;
}

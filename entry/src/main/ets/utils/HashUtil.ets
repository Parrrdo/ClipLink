import cryptoFramework from '@ohos.security.cryptoFramework';
import util from '@ohos.util';

/**
 * Hash utility - calculates SHA256 hash
 */
export class HashUtil {
  /**
   * Calculate SHA256 hash of text (uppercase hex)
   * Compatible with current mobile client hash rule
   */
  static async calculateTextHash(text: string): Promise<string> {
    try {
      const mdAlgorithm = cryptoFramework.createMd('SHA256');
      // TextEncoder 产出标准 UTF-8 字节，与 HTTP 层实际发送的编码一致。
      // 原先手写的 stringToBytes 按 UTF-16 码元逐个编码，会把 emoji 等
      // 非 BMP 字符（代理对）编成非法字节，导致哈希与服务端校验不一致。
      const data: cryptoFramework.DataBlob = {
        data: new util.TextEncoder().encodeInto(text)
      };
      
      await mdAlgorithm.update(data);
      const result = await mdAlgorithm.digest();
      
      return HashUtil.bytesToHex(new Uint8Array(result.data)).toUpperCase();
    } catch (error) {
      console.error('[HashUtil] calculateTextHash error:', JSON.stringify(error));
      throw new Error('Failed to calculate text hash');
    }
  }

  /**
   * Convert byte array to hex string
   */
  private static bytesToHex(bytes: Uint8Array): string {
    return Array.from(bytes)
      .map((b: number) => b.toString(16).padStart(2, '0'))
      .join('');
  }
}

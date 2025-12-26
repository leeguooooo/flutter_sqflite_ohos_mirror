import path from 'path'
import fs from 'fs'
import { injectNativeModules } from 'flutter-hvigor-plugin';

// 注入 native modules
injectNativeModules(__dirname, path.dirname(__dirname))

// 清理不支持的架构符号链接（OpenHarmony 不支持 x86_64 架构）
const entryOhModulesPath = path.join(__dirname, 'entry', 'oh_modules')
const x86_64LinkPath = path.join(entryOhModulesPath, 'flutter_native_x86_64')

// 无条件删除 x86_64 符号链接，因为 OpenHarmony 不支持该架构
if (fs.existsSync(x86_64LinkPath)) {
  try {
    // 无论符号链接是否有效，都直接删除，因为 OpenHarmony 不支持 x86_64
    fs.unlinkSync(x86_64LinkPath)
    console.log(`[hvigorconfig] 已删除不支持的架构符号链接: flutter_native_x86_64 (OpenHarmony 不支持 x86_64 架构)`)
  } catch (error: any) {
    // 如果删除失败，尝试强制删除（可能是目录而不是符号链接）
    try {
      if (fs.lstatSync(x86_64LinkPath).isDirectory()) {
        fs.rmSync(x86_64LinkPath, { recursive: true, force: true })
        console.log(`[hvigorconfig] 已删除不支持的架构目录: flutter_native_x86_64`)
      } else {
        fs.unlinkSync(x86_64LinkPath)
      }
    } catch (finalError) {
      console.warn(`[hvigorconfig] 无法删除 flutter_native_x86_64: ${finalError}`)
    }
  }
}
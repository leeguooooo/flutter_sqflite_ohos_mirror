import path from 'path'
import fs from 'fs'
import { injectNativeModules } from 'flutter-hvigor-plugin';

// 注入 native modules
injectNativeModules(__dirname, path.dirname(__dirname))

// 清理无效的架构符号链接
const entryOhModulesPath = path.join(__dirname, 'entry', 'oh_modules')
const x86_64LinkPath = path.join(entryOhModulesPath, 'flutter_native_x86_64')

if (fs.existsSync(x86_64LinkPath)) {
  try {
    // 检查符号链接指向的目录是否存在
    const stats = fs.lstatSync(x86_64LinkPath)
    if (stats.isSymbolicLink()) {
      const realPath = fs.realpathSync(x86_64LinkPath)
      if (!fs.existsSync(realPath)) {
        // 如果指向的目录不存在，删除符号链接
        fs.unlinkSync(x86_64LinkPath)
        console.log(`[hvigorconfig] 已删除无效的符号链接: flutter_native_x86_64 (指向不存在的目录)`)
      }
    }
  } catch (error: any) {
    // 如果 realpathSync 失败（通常是因为符号链接指向不存在的目录），删除它
    if (error.code === 'ENOENT' || error.message?.includes('ENOENT')) {
      try {
        fs.unlinkSync(x86_64LinkPath)
        console.log(`[hvigorconfig] 已删除无效的符号链接: flutter_native_x86_64 (${error.message})`)
      } catch (unlinkError) {
        // 忽略删除失败的错误
      }
    }
  }
}
import path from 'path'
import fs from 'fs'
import { injectNativeModules } from 'flutter-hvigor-plugin';

// 注入 native modules
injectNativeModules(__dirname, path.dirname(__dirname))

// 清理无效的架构符号链接
const entryOhModulesPath = path.join(__dirname, 'entry', 'oh_modules')

// 清理无效符号链接的函数
function cleanupInvalidSymlink(linkPath: string, linkName: string) {
  if (!fs.existsSync(linkPath)) {
    return
  }

  try {
    const stats = fs.lstatSync(linkPath)
    if (!stats.isSymbolicLink()) {
      return
    }

    // 尝试解析符号链接的目标路径
    let realPath: string
    try {
      realPath = fs.realpathSync(linkPath)
    } catch (error: any) {
      // 如果 realpathSync 失败，说明符号链接指向不存在的路径，直接删除
      if (error.code === 'ENOENT' || error.message?.includes('ENOENT')) {
        fs.unlinkSync(linkPath)
        console.log(`[hvigorconfig] 已删除无效的符号链接: ${linkName} (目标路径不存在)`)
        return
      }
      throw error
    }

    // 检查目标路径是否存在
    if (!fs.existsSync(realPath)) {
      fs.unlinkSync(linkPath)
      console.log(`[hvigorconfig] 已删除无效的符号链接: ${linkName} (目标路径不存在: ${realPath})`)
    }
  } catch (error: any) {
    // 如果检查过程中出错，尝试直接删除符号链接
    try {
      if (fs.existsSync(linkPath)) {
        const stats = fs.lstatSync(linkPath)
        if (stats.isSymbolicLink()) {
          fs.unlinkSync(linkPath)
          console.log(`[hvigorconfig] 已删除无效的符号链接: ${linkName} (检查失败: ${error.message})`)
        }
      }
    } catch (unlinkError) {
      // 忽略删除失败的错误
      console.warn(`[hvigorconfig] 无法删除符号链接 ${linkName}: ${unlinkError}`)
    }
  }
}

// 检查并清理所有 flutter_native_* 符号链接
if (fs.existsSync(entryOhModulesPath)) {
  // 获取目标平台（如果设置了的话）
  const targetPlatform = process.env.TARGET_PLATFORM || ''
  
  // 扫描所有 flutter_native_* 符号链接
  try {
    const entries = fs.readdirSync(entryOhModulesPath)
    for (const entry of entries) {
      if (entry.startsWith('flutter_native_')) {
        const linkPath = path.join(entryOhModulesPath, entry)
        cleanupInvalidSymlink(linkPath, entry)
        
        // 如果目标平台是 arm64，主动删除 x86_64 的符号链接（即使它看起来有效）
        // 这样可以避免构建系统尝试访问不需要的架构
        if (targetPlatform.includes('arm64') && entry.includes('x86_64')) {
          try {
            if (fs.existsSync(linkPath)) {
              const stats = fs.lstatSync(linkPath)
              if (stats.isSymbolicLink()) {
                fs.unlinkSync(linkPath)
                console.log(`[hvigorconfig] 已删除不需要的架构符号链接: ${entry} (目标平台: ${targetPlatform})`)
              }
            }
          } catch (error) {
            // 忽略删除失败的错误
          }
        }
      }
    }
  } catch (error) {
    console.warn(`[hvigorconfig] 扫描 oh_modules 目录时出错: ${error}`)
  }
}
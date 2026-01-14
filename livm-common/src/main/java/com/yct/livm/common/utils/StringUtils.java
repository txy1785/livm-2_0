package com.yct.livm.common.utils;

/**
 * @Author: Gx
 * @Date: 2026/1/13 - 01 - 13 - 14:58
 * @Description: 字符串工具类
 */
public class StringUtils {

    /**
     * 判断字符串是否有实际文本内容
     * 规则：非 null + 非空白字符串 + 不是全空白字符串（空格、制表符、换行等）
     * @param str 要判断的字符串
     * @return true=有文本，false=无文本（null/空/全空白）
     */
    public static boolean hasText(String str) {
        // 1.判断是否为null或空字符串
        if (str == null || str.isEmpty()) {
            return false;
        }

        // 2.遍历字符串。判断是否有非空白字符
        for (int i = 0; i < str.length(); i++) {
            // 2.1 判断字符是否是空白（空格、\t、\n等）
            if (!Character.isWhitespace(str.charAt(i))) {
                // 这里有一个不死空白的字符就通过校验，后续有其他限制可以在这里加
                return true;
            }
        }

        // 3.全是空白字符，返回false
        return false;
    }
}

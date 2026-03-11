package com.yct.livm.web.front.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.yct.livm.common.model.dto.NoteCreateDTO;
import com.yct.livm.common.model.dto.NoteUpdateDTO;
import com.yct.livm.common.model.pojo.SysNote;
import com.yct.livm.common.model.vo.Result;
import com.yct.livm.web.front.service.ISysNoteService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

/**
 * @Author: Gx
 * @Date: 2026/1/22 - 01 - 22 - 15:26
 * @Description:
 */
@RestController
@RequestMapping("/front/notes")
@Validated
public class NoteController {

    @Autowired
    private ISysNoteService noteService;

    /**
     * 分页获取笔记
     *
     * @param folderId
     * @param pageNum
     * @param pageSize
     * @return
     */
    @GetMapping
    public Result<IPage<SysNote>> list(@RequestParam Long folderId,
                                       @RequestParam(defaultValue = "1") Integer pageNum,
                                       @RequestParam(defaultValue = "10") Integer pageSize) {
        return Result.success(noteService.pageNotes(folderId, pageNum, pageSize));
    }

    /**
     * 获取笔记详情
     *
     * @param id
     * @return
     */
    @GetMapping("/{id}")
    public Result<SysNote> detail(@PathVariable Long id) {
        return Result.success(noteService.getDetail(id));
    }

    @GetMapping("/search")
    public Result<IPage<SysNote>> getSysNoteByTitle(
            @RequestParam(value = "keyword", required = false) String keyword,
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "10") Integer pageSize) {
        return Result.success(noteService.getDetailByTitle(keyword, pageNum, pageSize));
    }

    /**
     * 创建笔记
     *
     * @param dto
     * @return
     */
    @PostMapping
    public Result<Long> add(@Valid @RequestBody NoteCreateDTO dto) {
        return Result.success(noteService.createNote(dto));
    }

    @PutMapping("/{id}")
    public Result<Boolean> update(@PathVariable Long id, @Valid @RequestBody NoteUpdateDTO dto) {
        return Result.success(noteService.updateNote(id, dto));
    }

    @DeleteMapping("/{id}")
    public Result<Boolean> delete(@PathVariable Long id) {
        return Result.success(noteService.logicDeleteById(id));
    }

    /**
     * 下载笔记为Markdown文件
     *
     * @param id 笔记ID
     * @return Markdown文件
     */
    @GetMapping("/{id}/download")
    public ResponseEntity<byte[]> download(@PathVariable Long id) {
        SysNote note = noteService.getDetail(id);
        if (note == null) {
            return ResponseEntity.notFound().build();
        }

        // 构建Markdown内容
        // 格式：标题 + 分隔线 + 内容
        StringBuilder markdown = new StringBuilder();
        markdown.append("# ").append(note.getTitle()).append("\n\n");
        markdown.append("---\n\n");
        if (note.getContent() != null) {
            markdown.append(note.getContent());
        }

        // 转换为字节数组
        byte[] content = markdown.toString().getBytes(StandardCharsets.UTF_8);

        // 构建响应头
        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.parseMediaType("text/markdown; charset=utf-8"));

        // 设置文件名（使用笔记标题，如果包含特殊字符则使用ID）
        String originalFilename = sanitizeFilename(note.getTitle()) + ".md";

        // 处理中文文件名：使用RFC 5987标准编码
        // 方案：只使用 filename* 参数（RFC 5987），避免在 filename 参数中包含中文字符
        String contentDisposition;
        try {
            // 生成ASCII fallback文件名（用于旧浏览器）
            String asciiFilename = originalFilename.replaceAll("[^\\x00-\\x7F]", "_");
            if (asciiFilename.equals(originalFilename)) {
                // 如果文件名本身就是ASCII，直接使用
                contentDisposition = String.format("attachment; filename=\"%s\"", asciiFilename);
            } else {
                // 如果包含非ASCII字符，使用RFC 5987格式
                // 只使用 filename*，不设置 filename（避免Tomcat编码错误）
                String encodedFilename = URLEncoder.encode(originalFilename, StandardCharsets.UTF_8)
                        .replace("+", "%20"); // 将+替换为%20（空格）
                // 使用ASCII fallback作为filename，UTF-8编码的作为filename*
                contentDisposition = String.format("attachment; filename=\"%s\"; filename*=UTF-8''%s",
                        asciiFilename.replace("\"", "\\\""), // ASCII fallback
                        encodedFilename);
            }
            headers.set("Content-Disposition", contentDisposition);
        } catch (Exception e) {
            // 如果编码失败，使用纯ASCII文件名
            String safeFilename = "note_" + note.getId() + ".md";
            headers.setContentDispositionFormData("attachment", safeFilename);
        }

        headers.setContentLength(content.length);

        return ResponseEntity.ok()
                .headers(headers)
                .body(content);
    }

    /**
     * 清理文件名，移除不允许的字符
     *
     * @param filename 原始文件名
     * @return 清理后的文件名
     */
    private String sanitizeFilename(String filename) {
        if (filename == null || filename.trim().isEmpty()) {
            return "note";
        }
        // 移除或替换不允许的文件名字符：\ / : * ? " < > |
        return filename.replaceAll("[\\\\/:*?\"<>|]", "_")
                .replaceAll("\\s+", "_")  // 空格替换为下划线
                .trim();
    }
}

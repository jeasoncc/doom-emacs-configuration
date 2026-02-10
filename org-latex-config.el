;;; org-latex-config.el --- Org-mode LaTeX 导出配置 -*- lexical-binding: t; -*-

;;; Commentary:
;; 这个文件包含所有 Org-mode 导出为 PDF 的配置
;; 包括编译器设置、LaTeX 类定义、导出选项等

;;; Code:

;; ============================================================
;; 编译器设置 - 必须在 after! org 块中
;; ============================================================
(after! org
  ;; 强制使用 xelatex 作为默认编译器
  (setq org-latex-compiler "xelatex")
  
  ;; 使用 latexmk 进行智能编译
  (setq org-latex-pdf-process
        '("latexmk -xelatex -shell-escape -interaction=nonstopmode -f -pdf -output-directory=%o %f"))
  
  ;; 禁用代码块执行确认
  (setq org-confirm-babel-evaluate nil)
  
  ;; 禁用 Org mode 默认插入的包（我们在模板中已包含）
  (setq org-latex-default-packages-alist nil)
  (setq org-latex-packages-alist nil)
  
  ;; 自定义标题命令：使用封面设计
  (setq org-latex-title-command "\\makecover\\tableofcontents\\newpage")
  
  ;; 禁用默认目录（在标题命令中已包含）
  (setq org-latex-toc-command "")
  
  ;; ============================================================
  ;; 导出优化选项
  ;; ============================================================
  
  ;; 智能引号
  (setq org-export-with-smart-quotes t)
  
  ;; 包含作者和日期
  (setq org-export-with-author t)
  (setq org-export-with-date t)
  (setq org-export-with-creator nil)
  
  ;; 目录设置
  (setq org-export-with-toc t)
  (setq org-export-headline-levels 3)
  
  ;; 特殊字符和格式
  (setq org-export-with-emphasize t)
  (setq org-export-with-special-strings t)
  (setq org-export-with-sub-superscripts '{})  ; 只识别 a_{b} 格式
  
  ;; LaTeX 公式预览
  (setq org-format-latex-options
        (plist-put org-format-latex-options :scale 1.5))
  
  ;; 图片设置
  (setq org-image-actual-width '(800))
  (setq org-latex-images-centered t)
  
  ;; 表格设置
  (setq org-latex-tables-centered t)
  (setq org-latex-caption-above '(table image))
  
  ;; 代码块设置
  (setq org-src-fontify-natively t)
  (setq org-src-preserve-indentation t)
  (setq org-src-window-setup 'current-window)
  (setq org-src-tab-acts-natively t)
  
  ;; PDF 超链接样式
  (setq org-latex-hyperref-template
        "\\hypersetup{
 pdfauthor={%a},
 pdftitle={%t},
 pdfkeywords={%k},
 pdfsubject={%d},
 pdfcreator={%c},
 pdflang={%L},
 colorlinks=true,
 linkcolor=blue,
 urlcolor=blue,
 citecolor=blue
}\n")
  
  ;; ============================================================
  ;; LaTeX 类定义
  ;; ============================================================
  
  ;; 读取模板文件
  (let ((template-file (expand-file-name "latex-templates/article-template.tex" doom-user-dir)))
    (when (file-exists-p template-file)
      (setq org-latex-classes
            `(("article"
               ,(with-temp-buffer
                  (insert-file-contents template-file)
                  (buffer-string))
               ("\\section{%s}" . "\\section*{%s}")
               ("\\subsection{%s}" . "\\subsection*{%s}")
               ("\\subsubsection{%s}" . "\\subsubsection*{%s}")
               ("\\paragraph{%s}" . "\\paragraph*{%s}")
               ("\\subparagraph{%s}" . "\\subparagraph*{%s}"))))))
  
  ;; 设置默认类
  (setq org-latex-default-class "article"))

;; ============================================================
;; 自定义语言映射
;; ============================================================
(after! ox-latex
  (add-to-list 'org-latex-minted-langs '(bun "typescript")))

(provide 'org-latex-config)
;;; org-latex-config.el ends here

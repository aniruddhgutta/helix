//! Built-in file icons for the explorer. Glyphs are Nerd Font code points.

use std::{collections::HashMap, path::Path, sync::LazyLock};

use crate::graphics::Color;

pub const DIR: &str = "\u{f024b}";
pub const DIR_OPEN: &str = "\u{f0770}";
pub const DIR_EMPTY: &str = "\u{f0256}";

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Icon {
    pub glyph: &'static str,
    pub color: Option<Color>,
}

macro_rules! icons {
    ($($key:literal => $glyph:literal $(, $color:literal)?;)*) => {
        HashMap::from([$(($key, Icon {
            glyph: $glyph,
            color: None $(.or(Color::from_hex($color).ok()))?,
        })),*])
    };
}

static ICONS: LazyLock<HashMap<&'static str, Icon>> = LazyLock::new(|| {
    icons! {
        "text" => "\u{f15c}";
        "README.md" => "\u{eda4}";
        "LICENSE" => "\u{f05d1}", "#e7a933";
        "CHANGELOG.md" => "\u{f1da}", "#7bab43";
        ".gitignore" => "\u{e702}", "#f15233";
        ".gitattributes" => "\u{e702}", "#f15233";
        ".editorconfig" => "\u{e652}";
        ".env" => "\u{f489}";
        ".dockerignore" => "\u{f0868}", "#0096e6";
        "rs" => "\u{f1617}", "#fab387";
        "py" => "\u{f0320}", "#ffd94a";
        "c" => "\u{e61e}", "#b0c4de";
        "cpp" => "\u{e61d}", "#0288d1";
        "cs" => "\u{e7b2}", "#512bd4";
        "d" => "\u{e7af}", "#b03931";
        "ex" => "\u{e62d}", "#71567d";
        "fs" => "\u{e7a7}", "#2fb9da";
        "go" => "\u{f07d3}", "#00acd8";
        "hs" => "\u{f0c92}", "#5e5089";
        "java" => "\u{f0b37}", "#f58217";
        "js" => "\u{f031e}", "#f0dc4e";
        "ts" => "\u{f06e6}", "#3179c7";
        "kt" => "\u{f1219}", "#8a48fc";
        "html" => "\u{f031d}", "#f15c29";
        "css" => "\u{f031c}", "#9479b6";
        "scss" => "\u{f07ec}", "#d06599";
        "sh" => "\u{ebca}";
        "bash" => "\u{ebca}";
        "php" => "\u{f031f}", "#777bb3";
        "ps1" => "\u{f0a0a}", "#2670be";
        "dart" => "\u{e64c}", "#2db7f6";
        "ruby" => "\u{f0d2d}", "#d30000";
        "swift" => "\u{f06e5}", "#fba03d";
        "r" => "\u{f07d4}", "#236abd";
        "groovy" => "\u{e775}", "#4298b8";
        "scala" => "\u{e737}", "#db3331";
        "pl" => "\u{e67e}", "#006894";
        "clj" => "\u{e76a}", "#91b4ff";
        "jl" => "\u{e624}", "#cb3c33";
        "zig" => "\u{e6a9}", "#f7a41d";
        "f" => "\u{f121a}", "#734f96";
        "erl" => "\u{e7b1}", "#a90432";
        "ml" => "\u{e67a}", "#f29000";
        "cr" => "\u{e62f}";
        "svelte" => "\u{e697}", "#ff5620";
        "gd" => "\u{e65f}", "#478cbf";
        "nim" => "\u{e677}", "#efc743";
        "jsx" => "\u{e7ba}", "#61dafb";
        "tsx" => "\u{e7ba}", "#61dafb";
        "twig" => "\u{e61c}", "#a8bf21";
        "lua" => "\u{e620}", "#74c7ec";
        "vue" => "\u{e6a0}", "#40b884";
        "lisp" => "\u{e6b0}";
        "elm" => "\u{e7ce}", "#5b6379";
        "res" => "\u{e688}", "#ef5350";
        "sol" => "\u{e8a6}";
        "vala" => "\u{e8d1}", "#a972e4";
        "scm" => "\u{e6b1}", "#d53d32";
        "v" => "\u{e6ac}", "#5e87c0";
        "prisma" => "\u{e86e}";
        "ada" => "\u{e6b5}", "#195c19";
        "astro" => "\u{e735}", "#ed45cf";
        "m" => "\u{e82a}", "#ed8012";
        "rst" => "\u{e895}", "#74aada";
        "cl" => "\u{e853}";
        "njk" => "\u{e679}", "#53a553";
        "jinja" => "\u{e66f}";
        "bicep" => "\u{e63b}", "#529ab7";
        "wat" => "\u{e8e0}", "#644fef";
        "md" => "\u{f48a}";
        "make" => "\u{e673}";
        "cmake" => "\u{e794}", "#3eae2b";
        "nix" => "\u{f313}", "#4f73bd";
        "awk" => "\u{e741}";
        "ll" => "\u{e823}", "#09627d";
        "regex" => "\u{eb38}";
        "gql" => "\u{e7f4}", "#e534ab";
        "typst" => "\u{f37f}", "#5bc0af";
        "json" => "\u{e80b}";
        "toml" => "\u{e6b2}", "#a8403e";
        "xml" => "\u{f05c0}", "#8bc34a";
        "tex" => "\u{e81f}", "#008080";
        "todotxt" => "\u{e69c}", "#7cb342";
        "svg" => "\u{f0721}", "#ffb300";
        "png" => "\u{f03e}", "#26a69a";
        "jpeg" => "\u{f03e}", "#26a69a";
        "jpg" => "\u{f03e}", "#26a69a";
        "lock" => "\u{e672}", "#70797d";
        "Dockerfile" => "\u{f0868}", "#0096e6";
        "csv" => "\u{eefc}", "#1abb54";
        "ipynb" => "\u{e80f}", "#f47724";
        "ttf" => "\u{e659}", "#144cb7";
        "exe" => "\u{eae8}";
    }
});

/// The icon for a file: matched by exact file name (`README.md`), then by
/// extension (`rs`), falling back to the generic text icon.
pub fn file(path: &Path) -> Icon {
    path.file_name()
        .and_then(|n| n.to_str())
        .and_then(|n| ICONS.get(n))
        .or_else(|| {
            path.extension()
                .and_then(|e| e.to_str())
                .and_then(|e| ICONS.get(e))
        })
        .unwrap_or(&ICONS["text"])
        .to_owned()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn file_icons() {
        let rs = file(Path::new("src/main.rs"));
        assert_ne!(rs, file(Path::new("notes.unknown-ext")));
        assert_eq!(file(Path::new("a.unknown-ext")), ICONS["text"]);
        // an exact name beats its extension
        assert_ne!(file(Path::new("README.md")), file(Path::new("other.md")));
    }
}

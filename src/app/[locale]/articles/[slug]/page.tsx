import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { getTranslations, setRequestLocale } from "next-intl/server";
import ReactMarkdown from "react-markdown";
import remarkGfm from "remark-gfm";
import { Link } from "@/i18n/navigation";
import { locales, type Locale } from "@/i18n/routing";
import { buildPageMetadata } from "@/app/lib/metadata";
import { SHOW_DRAFTS, formatDate, getArticlesForLocale, getOwnArticle, getOwnArticleSlugs } from "@/app/lib/articles";
import { generateBlogPostingData } from "@/app/lib/seo";
import { PERSON, localeUrl } from "@/app/lib/site";
import Verdict from "@/app/components/ui/Verdict";
import { extractToc, headingId, nodeText } from "@/app/lib/toc";

type Props = { params: Promise<{ locale: string; slug: string }> };

export function generateStaticParams() {
  const slugs = getOwnArticleSlugs();
  return locales.flatMap((locale) => slugs.map((slug) => ({ locale, slug })));
}

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { slug } = await params;
  const locale = (await params).locale as Locale;
  const article = getOwnArticle(locale, slug);
  if (!article) return {};

  // Every locale can show the article (English falls back to Czech), so
  // hreflang lists the real translations and canonical points to the
  // original-language URL for untranslated fallbacks.
  return buildPageMetadata({
    locale,
    path: `/articles/${slug}`,
    title: `${article.title} | Richard Kousal`,
    description: article.excerpt,
    availableLocales: article.translations,
    canonical: article.isFallback ? localeUrl(article.lang, `/articles/${slug}`) : undefined,
    type: "article",
    publishedTime: article.date,
    tags: article.tags,
  });
}

export default async function ArticlePage({ params }: Props) {
  const { slug } = await params;
  const locale = (await params).locale as Locale;
  setRequestLocale(locale);

  const article = getOwnArticle(locale, slug);
  if (!article) notFound();

  const t = await getTranslations("common");
  const tArticles = await getTranslations("articles");
  const tFilters = await getTranslations("articles.filters");
  const toc = extractToc(article.content);

  // "Next article": the closest older own article in the same category, else the newest other one.
  const siblings = getArticlesForLocale(locale).filter(
    (a) => a.type === "own" && a.category === article.category && a.slug !== article.slug
  );
  const nextArticle =
    siblings.filter((a) => a.date <= article.date).sort((a, b) => b.date.localeCompare(a.date))[0] ??
    siblings.sort((a, b) => b.date.localeCompare(a.date))[0];

  return (
    <div className="container-page pb-14 pt-8 sm:py-20">
      {!article.isFallback && (
        <script
          type="application/ld+json"
          dangerouslySetInnerHTML={{
            __html: generateBlogPostingData({
              title: article.title,
              description: article.excerpt,
              slug: article.slug,
              date: article.date,
              lang: article.lang,
              tags: article.tags,
            }),
          }}
        />
      )}

      <nav aria-label="Breadcrumb" className="mb-5 sm:mb-8">
        <Link href="/articles" className="link text-sm" data-testid="back-to-articles">
          <span aria-hidden>←</span> {t("backToArticles")}
        </Link>
      </nav>

      <article lang={article.lang} className="mx-auto max-w-[40rem]" data-testid="article-detail">
        <header className="mb-8 sm:mb-10">
          <div className="mb-4 flex flex-wrap items-center gap-2">
            <Verdict kind={article.category === "qa-ai" ? "pass" : "info"}>{tFilters(article.category)}</Verdict>
            {article.status === "draft" && (
              <Verdict kind="warn" testId="article-badge">
                {t("draft")}
              </Verdict>
            )}
          </div>
          <h1 className="font-heading text-3xl font-bold leading-tight sm:text-4xl sm:tracking-tight">
            {article.title}
          </h1>
          <p className="mt-4 text-lg leading-relaxed text-muted">{article.excerpt}</p>
          <p className="mt-4 flex flex-wrap gap-x-3 font-mono text-xs text-muted">
            <time dateTime={article.date}>{formatDate(article.date, locale)}</time>
            <span aria-hidden>·</span>
            <span>{t("minRead", { minutes: article.readingMinutes })}</span>
          </p>
          {article.isFallback && (
            <p lang={locale} className="mt-6 rounded-lg border border-warn/40 bg-warn/[0.06] px-4 py-3 text-sm text-warn" data-testid="fallback-notice">
              {tArticles("fallbackNotice")}
            </p>
          )}
          {article.status === "draft" && (
            <p lang={locale} className="mt-4 font-mono text-xs text-warn">{tArticles("todoDraftNotice")}</p>
          )}
        </header>

        {toc.length >= 3 && (
          <nav
            aria-labelledby="article-toc-title"
            className="mb-8 rounded-lg border border-line px-5 py-4 sm:mb-10"
            data-testid="article-toc"
          >
            <p id="article-toc-title" lang={locale} className="font-mono text-xs uppercase tracking-wide text-muted">
              {tArticles("tocTitle")}
            </p>
            <ol className="mt-2 list-decimal space-y-0.5 pl-5 text-[0.95rem]">
              {toc.map((item) => (
                <li key={item.id}>
                  <a href={`#${item.id}`} className="link inline-block py-1">
                    {item.text}
                  </a>
                </li>
              ))}
            </ol>
          </nav>
        )}

        <div className="prose-article">
          <ReactMarkdown
            remarkPlugins={[remarkGfm]}
            components={{
              h2: ({ children }) => <h2 id={headingId(nodeText(children))}>{children}</h2>,
              // "> ❓ ..." is a note for the author: shown in dev as a dashed box, never in production.
              blockquote: ({ children }) => {
                if (!nodeText(children).trimStart().startsWith("❓")) return <blockquote>{children}</blockquote>;
                if (!SHOW_DRAFTS) return null;
                return (
                  <aside
                    className="rounded-lg border border-dashed border-warn/50 bg-warn/[0.06] px-4 py-3 text-sm leading-relaxed text-warn"
                    data-testid="author-note"
                  >
                    <p className="mb-1 font-mono text-xs uppercase tracking-wide">{tArticles("authorNote")}</p>
                    {children}
                  </aside>
                );
              },
            }}
          >
            {article.content}
          </ReactMarkdown>
        </div>

        {article.tags.length > 0 && (
          <ul className="mt-12 flex flex-wrap gap-1.5 border-t border-line pt-6" aria-label="Tags">
            {article.tags.map((tag) => (
              <li key={tag} className="chip">#{tag}</li>
            ))}
          </ul>
        )}

        <footer className="mt-10 space-y-6" data-testid="article-end">
          <p lang={locale} className="leading-relaxed text-muted">
            {tArticles("endNote")}{" "}
            <a href={PERSON.linkedin} target="_blank" rel="noopener noreferrer" className="link">
              LinkedIn
              <span className="sr-only"> {t("opensInNewTab")}</span>
            </a>
            .
          </p>
          {nextArticle && (
            <Link
              href={`/articles/${nextArticle.slug}`}
              className="card card-interactive block p-5"
              data-testid="next-article"
            >
              <span lang={locale} className="font-mono text-xs uppercase tracking-wide text-muted">
                {tArticles("nextArticle")}
              </span>
              <span lang={nextArticle.lang} className="mt-1 block font-heading text-lg font-semibold leading-snug text-ink">
                {nextArticle.title}
              </span>
            </Link>
          )}
          <Link href="/articles" className="link inline-block py-1 text-sm">
            <span aria-hidden>←</span> {t("backToArticles")}
          </Link>
        </footer>
      </article>
    </div>
  );
}

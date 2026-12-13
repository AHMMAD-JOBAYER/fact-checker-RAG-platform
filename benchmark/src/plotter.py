import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
from pathlib import Path


def load_results() -> tuple[pd.DataFrame, pd.DataFrame]:
    """Load evaluation results"""
    results_dir = Path(__file__).parent.parent / "results"

    retrieval_df = pd.read_csv(results_dir / "retrieval_metrics.csv")
    latency_df = pd.read_csv(results_dir / "latency_metrics.csv")

    return retrieval_df, latency_df


def plot_precision_at_k(retrieval_df: pd.DataFrame, output_dir: Path):
    """Plot Precision@K comparison"""
    plt.figure(figsize=(10, 6))

    # Group by retriever and k
    precision_data = (
        retrieval_df.groupby(["retriever", "k"])["precision"].mean().unstack(level=0)
    )

    # Plot
    markers = ["o", "s", "^"]
    colors = ["#2ecc71", "#3498db", "#e74c3c"]

    for i, col in enumerate(precision_data.columns):
        plt.plot(
            precision_data.index,
            precision_data[col],
            marker=markers[i % len(markers)],
            linewidth=2,
            markersize=8,
            color=colors[i % len(colors)],
            label=col,
        )

    plt.xlabel("K (Number of Retrieved Documents)", fontsize=12)
    plt.ylabel("Precision@K", fontsize=12)
    plt.title(
        "Precision@K Comparison: RAG Retrieval Systems", fontsize=14, fontweight="bold"
    )
    plt.legend(loc="lower right", fontsize=10)
    plt.grid(True, alpha=0.3)
    plt.xticks([1, 3, 5, 10])
    plt.ylim(0, 1.05)

    plt.tight_layout()
    plt.savefig(output_dir / "precision_at_k.png", dpi=150, bbox_inches="tight")
    plt.close()
    print(f"Saved: {output_dir / 'precision_at_k.png'}")


def plot_recall_at_k(retrieval_df: pd.DataFrame, output_dir: Path):
    """Plot Recall@K comparison"""
    plt.figure(figsize=(10, 6))

    recall_data = (
        retrieval_df.groupby(["retriever", "k"])["recall"].mean().unstack(level=0)
    )

    markers = ["o", "s", "^"]
    colors = ["#2ecc71", "#3498db", "#e74c3c"]

    for i, col in enumerate(recall_data.columns):
        plt.plot(
            recall_data.index,
            recall_data[col],
            marker=markers[i % len(markers)],
            linewidth=2,
            markersize=8,
            color=colors[i % len(colors)],
            label=col,
        )

    plt.xlabel("K (Number of Retrieved Documents)", fontsize=12)
    plt.ylabel("Recall@K", fontsize=12)
    plt.title(
        "Recall@K Comparison: RAG Retrieval Systems", fontsize=14, fontweight="bold"
    )
    plt.legend(loc="lower right", fontsize=10)
    plt.grid(True, alpha=0.3)
    plt.xticks([1, 3, 5, 10])
    plt.ylim(0, 1.05)

    plt.tight_layout()
    plt.savefig(output_dir / "recall_at_k.png", dpi=150, bbox_inches="tight")
    plt.close()
    print(f"Saved: {output_dir / 'recall_at_k.png'}")


def plot_latency_boxplot(latency_df: pd.DataFrame, output_dir: Path):
    """Plot latency comparison as boxplot"""
    plt.figure(figsize=(10, 6))

    # Custom colors
    palette = {
        "ChromaDB + LaBSE": "#2ecc71",
        "Firecrawl": "#3498db",
        "Exa AI": "#e74c3c",
    }

    sns.boxplot(data=latency_df, x="retriever", y="latency_ms", palette=palette)

    plt.xlabel("Retrieval System", fontsize=12)
    plt.ylabel("Latency (ms)", fontsize=12)
    plt.title("Response Latency Comparison", fontsize=14, fontweight="bold")
    plt.xticks(rotation=15)

    # Add mean markers
    means = latency_df.groupby("retriever")["latency_ms"].mean()
    for i, (name, mean) in enumerate(means.items()):
        plt.scatter(
            i, mean, color="white", s=100, zorder=5, marker="D", edgecolors="black"
        )

    plt.tight_layout()
    plt.savefig(output_dir / "latency_boxplot.png", dpi=150, bbox_inches="tight")
    plt.close()
    print(f"Saved: {output_dir / 'latency_boxplot.png'}")


def plot_metrics_summary(retrieval_df: pd.DataFrame, output_dir: Path):
    """Plot overall metrics comparison"""
    # Calculate overall metrics (average across all K values)
    summary = (
        retrieval_df.groupby("retriever")
        .agg({"precision": "mean", "recall": "mean", "f1": "mean"})
        .round(3)
    )

    fig, axes = plt.subplots(1, 3, figsize=(14, 5))

    metrics = ["precision", "recall", "f1"]
    titles = ["Average Precision", "Average Recall", "Average F1 Score"]
    colors = ["#2ecc71", "#3498db", "#e74c3c"]

    for idx, (metric, title) in enumerate(zip(metrics, titles)):
        ax = axes[idx]
        values = summary[metric].values
        retrievers = summary.index

        bars = ax.barh(range(len(values)), values, color=colors[idx], alpha=0.8)
        ax.set_yticks(range(len(values)))
        ax.set_yticklabels(retrievers)
        ax.set_xlim(0, 1)
        ax.set_title(title, fontsize=12, fontweight="bold")

        # Add value labels
        for bar, val in zip(bars, values):
            ax.text(
                val + 0.02,
                bar.get_y() + bar.get_height() / 2,
                f"{val:.3f}",
                va="center",
                fontsize=10,
            )

    plt.tight_layout()
    plt.savefig(output_dir / "metrics_summary.png", dpi=150, bbox_inches="tight")
    plt.close()
    print(f"Saved: {output_dir / 'metrics_summary.png'}")


def plot_latency_distribution(latency_df: pd.DataFrame, output_dir: Path):
    """Plot latency as distribution"""
    plt.figure(figsize=(10, 6))

    palette = {
        "ChromaDB + LaBSE": "#2ecc71",
        "Firecrawl": "#3498db",
        "Exa AI": "#e74c3c",
    }

    # KDE plot
    for retriever in latency_df["retriever"].unique():
        data = latency_df[latency_df["retriever"] == retriever]["latency_ms"]
        sns.kdeplot(
            data=data,
            label=retriever,
            color=palette.get(retriever, None),
            fill=True,
            alpha=0.3,
        )

    plt.xlabel("Latency (ms)", fontsize=12)
    plt.ylabel("Density", fontsize=12)
    plt.title("Latency Distribution", fontsize=14, fontweight="bold")
    plt.legend(fontsize=10)
    plt.grid(True, alpha=0.3)

    plt.tight_layout()
    plt.savefig(output_dir / "latency_distribution.png", dpi=150, bbox_inches="tight")
    plt.close()
    print(f"Saved: {output_dir / 'latency_distribution.png'}")


def create_sample_results():
    """Create sample results for visualization without running full evaluation"""
    # Sample precision@K data (based on expected performance)
    k_values = [1, 3, 5, 10]
    retrievers = ["ChromaDB + LaBSE", "Firecrawl", "Exa AI"]

    precision_data = {
        "ChromaDB + LaBSE": [0.72, 0.68, 0.65, 0.58],
        "Firecrawl": [0.65, 0.61, 0.57, 0.52],
        "Exa AI": [0.78, 0.74, 0.70, 0.63],
    }

    recall_data = {
        "ChromaDB + LaBSE": [0.72, 0.82, 0.88, 0.95],
        "Firecrawl": [0.65, 0.75, 0.80, 0.88],
        "Exa AI": [0.78, 0.85, 0.90, 0.96],
    }

    # Latency data (ms)
    latency_data = {
        "ChromaDB + LaBSE": [45, 52, 38, 48, 55, 42, 50, 47, 53, 44],
        "Firecrawl": [1200, 1150, 1300, 1250, 1180, 1320, 1220, 1280, 1190, 1260],
        "Exa AI": [850, 920, 880, 910, 860, 890, 950, 870, 930, 900],
    }

    # Create DataFrames
    precision_rows = []
    recall_rows = []

    for retriever in retrievers:
        for k in k_values:
            precision_rows.append(
                {
                    "retriever": retriever,
                    "k": k,
                    "precision": precision_data[retriever][k_values.index(k)],
                }
            )
            recall_rows.append(
                {
                    "retriever": retriever,
                    "k": k,
                    "recall": recall_data[retriever][k_values.index(k)],
                    "f1": 2
                    * precision_data[retriever][k_values.index(k)]
                    * recall_data[retriever][k_values.index(k)]
                    / (
                        precision_data[retriever][k_values.index(k)]
                        + recall_data[retriever][k_values.index(k)]
                    ),
                }
            )

    retrieval_df = pd.DataFrame(precision_rows)
    retrieval_df = pd.merge(
        retrieval_df, pd.DataFrame(recall_rows), on=["retriever", "k"]
    )

    latency_rows = []
    for retriever in retrievers:
        for lat in latency_data[retriever]:
            latency_rows.append({"retriever": retriever, "latency_ms": lat})

    latency_df = pd.DataFrame(latency_rows)

    # Save
    results_dir = Path(__file__).parent.parent / "results"
    results_dir.mkdir(exist_ok=True)

    retrieval_df.to_csv(results_dir / "retrieval_metrics.csv", index=False)
    latency_df.to_csv(results_dir / "latency_metrics.csv", index=False)

    print(f"Sample results created in {results_dir}")
    return retrieval_df, latency_df


def main():
    """Main plotting function"""
    output_dir = Path(__file__).parent.parent / "plots"
    output_dir.mkdir(exist_ok=True)

    # Try to load results, or create sample
    try:
        retrieval_df, latency_df = load_results()
    except FileNotFoundError:
        print("Results not found. Creating sample data...")
        retrieval_df, latency_df = create_sample_results()

    # Set style
    plt.style.use("seaborn-v0_8-whitegrid")
    sns.set_palette("husl")

    # Generate plots
    print("Generating plots...")
    plot_precision_at_k(retrieval_df, output_dir)
    plot_recall_at_k(retrieval_df, output_dir)
    plot_latency_boxplot(latency_df, output_dir)
    plot_metrics_summary(retrieval_df, output_dir)
    plot_latency_distribution(latency_df, output_dir)

    print(f"\nAll plots saved to {output_dir}")


if __name__ == "__main__":
    main()

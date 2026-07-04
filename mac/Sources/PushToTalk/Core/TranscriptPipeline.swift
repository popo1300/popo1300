/// Extension point for future stages (custom dictionary, AI reformatting,
/// ChatGPT/Claude Code/Obsidian hand-off). MVP ships with zero stages,
/// so `run` is a passthrough.
protocol TranscriptPipelineStage {
    func process(_ text: String) -> String
}

final class TranscriptPipeline {
    private var stages: [TranscriptPipelineStage] = []

    func addStage(_ stage: TranscriptPipelineStage) {
        stages.append(stage)
    }

    func run(_ text: String) -> String {
        stages.reduce(text) { partial, stage in stage.process(partial) }
    }
}

# Copy to check_rules.config.psd1 (next to check_rules.ps1) and edit.
# Any key you leave out keeps the default from check_rules.ps1.
# Paths are relative to the project root.
@{
    JsonDirs         = @('Content\Data')
    ContentDir       = 'Content'

    BuilderDir       = 'Tools\AssetPipeline'
    BuilderScripts   = @('01_build_level.py', '02_import_props.py')

    NoticesFile      = 'THIRD_PARTY_NOTICES.md'
    ArtDir           = 'Content\Art'
    NoticesMap       = @{ 'KenneyProps' = 'Kenney'; 'Megascans' = 'Quixel' }
    NoticesSkip      = @('Materials')

    ForbiddenPattern = ''
}

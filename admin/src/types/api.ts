export type UserRole = 'admin' | 'teacher' | 'parent' | 'student';
export type QuestionType = 'mcq' | 'true_false' | 'fill_blank' | 'matching' | 'interactive';
export type Difficulty = 'easy' | 'medium' | 'hard';
export type QuestionStatus =
  | 'draft'
  | 'pending'
  | 'approved'
  | 'published'
  | 'rejected'
  | 'changes_requested'
  | 'archived';

export type InteractionSlug =
  | 'object_counting'
  | 'drag_drop'
  | 'sequence_puzzle'
  | 'interactive_matching'
  | 'object_exploration'
  | 'math_blocks'
  | 'character_quiz';

export interface User {
  id: number;
  name: string;
  username?: string | null;
  email?: string | null;
  primary_role: UserRole;
  is_active: boolean;
  last_login_at?: string | null;
  questions_count?: number;
}

export interface SchoolClass {
  id: number;
  grade_number: number;
  code: string;
  name_en: string;
  name_hi: string;
  description_en?: string | null;
  description_hi?: string | null;
  sort_order: number;
  is_active: boolean;
}

export interface Subject {
  id: number;
  code: string;
  name_en: string;
  name_hi: string;
  description_en?: string | null;
  description_hi?: string | null;
  icon_key?: string | null;
  color_hex: string;
  sort_order: number;
  is_active: boolean;
}

export interface Topic {
  id: number;
  class_id: number;
  subject_id: number;
  code: string;
  name_en: string;
  name_hi: string;
  sort_order: number;
  is_active: boolean;
  school_class?: SchoolClass;
  subject?: Subject;
}

export interface QuestionTranslation {
  id?: number;
  language_code: 'en' | 'hi';
  question_text: string;
  explanation_text?: string | null;
  hint_text?: string | null;
  audio_media_id?: number | null;
}

export interface QuestionOption {
  id?: number;
  option_key: string;
  sort_order: number;
  is_correct: boolean;
  media_id?: number | null;
  translations?: Array<{ language_code: 'en' | 'hi'; option_text: string }>;
}

export interface QuestionMatch {
  id?: number;
  pair_key: string;
  sort_order: number;
  translations?: Array<{ language_code: 'en' | 'hi'; left_text: string; right_text: string }>;
}

export interface QuestionBlank {
  id?: number;
  blank_key: string;
  blank_index: number;
  case_sensitive: boolean;
  answers?: Array<{ accepted_answer: string; is_primary: boolean; language_code?: string | null }>;
}

export interface QuestionReview {
  id: number;
  action: string;
  comments?: string | null;
  reviewed_at?: string | null;
  created_at: string;
  reviewer?: { id: number; name: string; email?: string };
  submitter?: { id: number; name: string; email?: string };
}

export interface InteractionType {
  id: number;
  slug: InteractionSlug;
  name_en: string;
  name_hi: string;
  description?: string | null;
  current_schema_version: number;
  min_renderer_version: number;
  templates?: InteractionTemplate[];
}

export interface InteractionTemplate {
  id: number;
  interaction_type_id: number;
  slug: string;
  name_en: string;
  name_hi: string;
  schema_version: number;
  default_config: Record<string, unknown>;
  interaction_type?: InteractionType;
}

export interface EditorComponent {
  id: number;
  component_key: string;
  category: string;
  label_en: string;
  label_hi: string;
  icon_name: string;
  default_props: Record<string, unknown>;
  prop_schema: Record<string, unknown>;
}

export interface QuestionMedia {
  id: number;
  question_id?: number | null;
  media_role: string;
  file_path: string;
  original_filename: string;
  mime_type: string;
  file_size_bytes: number;
  checksum_sha256: string;
  alt_text_en?: string | null;
  alt_text_hi?: string | null;
  asset_version: number;
  created_at: string;
}

export interface CharacterAnimation {
  id: number;
  character_id: number;
  state_key: string;
  format: 'rive' | 'lottie';
  file_path: string;
  duration_ms?: number | null;
  asset_version: number;
  is_published: boolean;
}

export interface CharacterMessage {
  id: number;
  character_id: number;
  event_key: string;
  language_code: 'en' | 'hi';
  message_text: string;
  audio_path?: string | null;
}

export interface Character {
  id: number;
  slug: string;
  name_en: string;
  name_hi: string;
  description_en?: string | null;
  description_hi?: string | null;
  is_active: boolean;
  animations?: CharacterAnimation[];
  messages?: CharacterMessage[];
}

export interface GameConfig {
  id: number;
  slug: string;
  name_en: string;
  name_hi: string;
  description_en?: string | null;
  description_hi?: string | null;
  game_engine_type: string;
  config_json: Record<string, unknown>;
  icon_key: string;
  is_active: boolean;
  sort_order: number;
}

export interface AppRelease {
  id: number;
  version_number: number;
  release_notes?: string | null;
  min_renderer_version: number;
  manifest_checksum?: string | null;
  status: string;
  published_at?: string | null;
  release_questions_count?: number;
  release_assets_count?: number;
  publisher?: { id: number; name: string };
}

export interface Question {
  id: number;
  uuid: string;
  class_id: number;
  subject_id: number;
  topic_id?: number | null;
  created_by: number;
  question_type: QuestionType;
  difficulty: Difficulty;
  status: QuestionStatus;
  current_version: number;
  published_version_id?: number | null;
  canonical_answer?: Record<string, unknown> | null;
  points: number;
  estimated_seconds: number;
  is_interactive: boolean;
  created_at: string;
  updated_at: string;
  school_class?: SchoolClass;
  subject?: Subject;
  topic?: Topic | null;
  creator?: User;
  translations?: QuestionTranslation[];
  options?: QuestionOption[];
  matches?: QuestionMatch[];
  blanks?: QuestionBlank[];
  reviews?: QuestionReview[];
  primary_interaction?: {
    id: number;
    schema_version: number;
    renderer_version: number;
    config_json: Record<string, unknown>;
    interaction_type?: InteractionType;
  } | null;
  character_setting?: {
    character_id: number;
    intro_state: string;
    success_state: string;
    failure_state: string;
    custom_intro_en?: string | null;
    custom_intro_hi?: string | null;
    show_character: boolean;
  } | null;
}

export interface LearningWorld {
  id: number;
  slug: string;
  name_en: string;
  name_hi: string;
  description_en?: string | null;
  description_hi?: string | null;
  icon_key: string;
  color_hex: string;
  sort_order: number;
  published_activities_count?: number;
}

export interface ActivityTypeItem {
  id: number;
  slug: string;
  name_en: string;
  name_hi: string;
  description?: string | null;
  current_schema_version: number;
}

export interface ActivityTemplateItem {
  id: number;
  activity_type_id: number;
  slug: string;
  name_en: string;
  name_hi: string;
  age_group: string;
  default_config: Record<string, unknown>;
}

export interface ActivityAssetItem {
  id: number;
  asset_key: string;
  asset_type: 'image' | 'svg' | 'audio' | 'lottie' | 'rive';
  name_en: string;
  name_hi: string;
  file_path?: string | null;
  svg_content?: string | null;
}

export interface ActivityTranslation {
  id?: number;
  language_code: 'en' | 'hi';
  title: string;
  instruction_text: string;
  hint_text?: string | null;
  positive_feedback?: string | null;
  audio_path?: string | null;
}

export interface ToddlerActivity {
  id: number;
  uuid: string;
  learning_world_id: number;
  activity_type_id: number;
  age_group: '2-3' | '3-4' | '4-5';
  difficulty: 'easy' | 'medium' | 'hard';
  status: string;
  stars_reward: number;
  sticker_key?: string | null;
  current_version: number;
  learning_world?: LearningWorld;
  activity_type?: ActivityTypeItem;
  translations?: ActivityTranslation[];
  configuration?: {
    schema_version: number;
    renderer_version: number;
    config_json: Record<string, unknown>;
    milo_settings_json?: Record<string, unknown> | null;
  } | null;
  answer?: {
    answer_type: string;
    answer_json: Record<string, unknown>;
  } | null;
  creator?: { id: number; name: string; email?: string | null } | null;
  reviews?: Array<{ id: number; decision: string; comments?: string | null; created_at: string }>;
  updated_at?: string;
}

export interface ApiEnvelope<T> {
  success: boolean;
  message: string;
  data: T;
  meta?: {
    current_page: number;
    per_page: number;
    total: number;
    last_page: number;
  };
  errors?: Record<string, string[]>;
}

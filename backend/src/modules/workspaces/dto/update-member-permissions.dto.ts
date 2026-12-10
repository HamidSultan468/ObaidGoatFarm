import { ArrayMaxSize, IsArray, IsIn } from 'class-validator';
import { APP_FEATURES } from '../../../common/decorators/feature.decorator.js';

/** The features to turn off for one member (D079); every other feature stays on. */
export class UpdateMemberPermissionsDto {
  @IsArray()
  @ArrayMaxSize(APP_FEATURES.length)
  @IsIn(APP_FEATURES, { each: true })
  deniedFeatures!: string[];
}

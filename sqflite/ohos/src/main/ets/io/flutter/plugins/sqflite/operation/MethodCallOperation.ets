/*
* Copyright (c) 2023 Hunan OpenValley Digital Industry Development Co., Ltd.
* Licensed under the Apache License, Version 2.0 (the "License");
* you may not use this file except in compliance with the License.
* You may obtain a copy of the License at
*
*     http://www.apache.org/licenses/LICENSE-2.0
*
* Unless required by applicable law or agreed to in writing, software
* distributed under the License is distributed on an "AS IS" BASIS,
* WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
* See the License for the specific language governing permissions and
* limitations under the License.
*/

import { Any, Log } from '@ohos/flutter_ohos';
import MethodCall from '@ohos/flutter_ohos/src/main/ets/plugin/common/MethodCall';
import { MethodResult } from '@ohos/flutter_ohos/src/main/ets/plugin/common/MethodChannel';
import { BaseOperation } from './BaseOperation';
import { OperationResult } from './OperationResult';
import { deviceInfo } from '@kit.BasicServicesKit';
import { Constant } from '../OhosConstant';

// Define basic types for SQL arguments
type SqlValue = string | number | boolean | bigint | Array<number> | null | undefined;
type SqlArgument = SqlValue;

// Define interface for TypedArray-like objects
// Note: ArkTS doesn't support indexed signatures, so we define minimal interface
interface TypedArrayLike {
  BYTES_PER_ELEMENT?: number;
  length: number;
}

// Define interface for array-like objects that can be converted
interface ArrayLikeObject {
  length: number;
}

export class MethodCallOperation extends BaseOperation {
  public result: Result;
  private methodCall: MethodCall;

  constructor(methodCall: MethodCall, result: MethodResult) {
    super();
    this.methodCall = methodCall;
    this.result = new Result(result);
  }

  getMethod(): string {
    return this.methodCall.method;
  }

  getArgument<T>(key: string): T {
    let argument: T = this.methodCall.argument(key);
    let sdkApiVersion = deviceInfo.sdkApiVersion;
    let isApproved =
      ((key == Constant.PARAM_SQL_ARGUMENTS) || (key == Constant.PARAM_OPERATIONS)) && (argument instanceof Array) &&
        (sdkApiVersion >= Constant.API_20);
    if (isApproved) {
      if (key == Constant.PARAM_OPERATIONS) {
        (argument as Array<Record<string, SqlArgument>>).forEach((argument_map: Record<string, SqlArgument>) => {
          let list_value: Array<SqlArgument> = argument_map["arguments"] as Array<SqlArgument>;
          if(list_value){
            this.convertArguments(list_value);
          }
        })
      } else {
        this.convertArguments(argument as Array<SqlArgument>);
      }
    }
    return argument;
  }

  // Convert arguments to ensure compatibility with OHOS RDB
  private convertArguments(args: Array<SqlArgument>): void {
    if (!(args instanceof Array)) {
      return;
    }
    args.forEach((value: SqlArgument, index: number) => {
      // Handle bigint by converting to string
      if (typeof value === "bigint") {
        args[index] = value.toString();
      } 
      // Handle array-like objects (including Uint8List/TypedArray)
      else if (Array.isArray(value)) {
        // For byte arrays, ensure they're properly handled
        if (this.isUint8Array(value)) {
          args[index] = Array.from(value);
        } else {
          // For other arrays, ensure they're mutable
          args[index] = Array.from(value);
        }
      } 
      // Handle typed arrays
      else if (this.isTypedArray(value)) {
        // At this point, value is confirmed to be an object (not array) with BYTES_PER_ELEMENT
        // Convert typed array to regular array
        if (value != null && typeof value === 'object' && !Array.isArray(value)) {
          // Use helper method to convert TypedArray to number array
          const result = this.convertTypedArrayToNumberArray(value);
          args[index] = result;
        }
      }
      // Handle other objects
      else if (value != null && typeof value === "object") {
        // No conversion needed for objects
        args[index] = value;
      }
      // For other types (string, number, boolean, null, undefined), no conversion needed
    });
  }

  // Convert TypedArray to number array
  private convertTypedArrayToNumberArray(value: SqlArgument): Array<number> {
    if (value == null || typeof value !== 'object' || Array.isArray(value)) {
      return [];
    }
    // Try using Array.from with explicit type parameter
    // First check if value has Symbol.iterator (is iterable)
    const objValue = value as Object;
    // Use Array.from with explicit generic type parameter
    // Create an array-like wrapper that can be converted
    const arrayLikeObj = value as ArrayLikeObject;
    const length = arrayLikeObj.length;
    
    // Try Array.from with explicit type - if it works, use it
    // Otherwise fall back to manual conversion
    try {
      // Attempt to use Array.from with type assertion
      // Convert to Iterable or use slice if available
      const arrayResult = Array.from<number>(objValue as Iterable<number>);
      return arrayResult;
    } catch (e) {
      // Fallback: manually convert by accessing elements
      const result: number[] = [];
      const objRecord = value as Record<string, number>;
      for (let i = 0; i < length; i++) {
        const keyStr = i.toString();
        const element = objRecord[keyStr];
        // Check if element exists and is a number
        if (element !== undefined && element !== null && typeof element === 'number') {
          result.push(element);
        }
      }
      return result;
    }
  }

  // Check if value is a TypedArray (like Uint8Array)
  private isTypedArray(value: SqlArgument): boolean {
    if (value == null || typeof value !== 'object') {
      return false;
    }
    // Exclude arrays from this check
    if (Array.isArray(value)) {
      return false;
    }
    const typedArray = value as TypedArrayLike;
    return typedArray.BYTES_PER_ELEMENT !== undefined;
  }

  // Check if an array is a Uint8List-like array (all elements are numbers in 0-255 range)
  private isUint8Array(arr: SqlArgument): boolean {
    if (arr == null || typeof arr !== 'object') {
      return false;
    }
    try {
      if (arr instanceof Uint8Array) {
        return true;
      }
    } catch (e) {
      // Ignore error if Uint8Array is not available
    }
    if (!Array.isArray(arr) || arr.length === 0) {
      return false;
    }
    // Check if all elements are numbers in byte range (0-255)
    // Sample first 10 elements to determine if it's a byte array
    let sampleSize = Math.min(arr.length, 10);
    for (let i = 0; i < sampleSize; i++) {
      const val = arr[i];
      if (typeof val !== "number") {
        return false;
      }
      const numVal = val as number;
      if (numVal < 0 || numVal > 255 || !Number.isInteger(numVal)) {
        return false;
      }
    }
    // If sample passes and array is reasonably sized, assume it's a byte array
    return true;
  }

  hasArgument(key: string): boolean {
    return this.methodCall.hasArgument(key);
  }

  protected getOperationResult(): OperationResult {
    return this.result;
  }
}

class Result implements OperationResult {
  private result: MethodResult;

  constructor(result: MethodResult) {
    this.result = result;
  }

  success(result: Object): void {
    this.result.success(result);
  }

  error(errorCode: string, errorMessage: string, data: Object): void {
    this.result.error(errorCode, errorMessage, data);
  }
}